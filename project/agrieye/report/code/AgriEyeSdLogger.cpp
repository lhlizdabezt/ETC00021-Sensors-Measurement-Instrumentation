#include "AgriEyeSdLogger.h"

#include "FS.h"
#include "SD_MMC.h"
#include "esp_system.h"

#include <stdio.h>
#include <string.h>

namespace {
constexpr char kRootDirectory[] = "/agrieye";
constexpr char kImageDirectory[] = "/agrieye/images";
constexpr char kMetadataPath[] = "/agrieye/events.csv";

bool ensureDirectory(const char *path) {
  return SD_MMC.exists(path) || SD_MMC.mkdir(path);
}
}  // namespace

bool AgriEyeSdLogger::begin(
  const char *firmwareVersion,
  const char *modelSha256
) {
  mounted_ = false;
  savedCount_ = 0;
  cardBytes_ = 0;
  snprintf(
    firmwareVersion_, sizeof(firmwareVersion_), "%s",
    firmwareVersion == nullptr ? "unknown" : firmwareVersion
  );
  snprintf(
    modelSha256_, sizeof(modelSha256_), "%s",
    modelSha256 == nullptr ? "unknown" : modelSha256
  );

  // true = SD_MMC 1-bit: CLK GPIO14, CMD GPIO15, D0 GPIO2.
  // Khong dung GPIO4/D1 va GPIO12/D2 cua che do 4-bit.
  if (!SD_MMC.begin("/sdcard", true)) {
    Serial.println("[SD] Khong mount duoc the; AI van chay khong ghi log.");
    return false;
  }
  if (SD_MMC.cardType() == CARD_NONE) {
    Serial.println("[SD] Khong phat hien the nho.");
    SD_MMC.end();
    return false;
  }
  if (!ensureDirectory(kRootDirectory) || !ensureDirectory(kImageDirectory)) {
    Serial.println("[SD] Khong tao duoc /agrieye/images.");
    SD_MMC.end();
    return false;
  }

  File metadata = SD_MMC.open(kMetadataPath, FILE_APPEND);
  if (!metadata) {
    Serial.println("[SD] Khong mo duoc events.csv.");
    SD_MMC.end();
    return false;
  }
  if (metadata.size() == 0) {
    metadata.println(
      "session,sequence,file,status,class_id,label,confidence,margin,"
      "mean_luma,luma_stddev,edge_mean,firmware,model_sha256,human_label"
    );
  }
  metadata.close();

  sessionId_ = esp_random() ^ static_cast<uint32_t>(ESP.getEfuseMac());
  cardBytes_ = SD_MMC.cardSize();
  mounted_ = true;
  Serial.printf(
    "[SD] FAT/SD_MMC 1-bit san sang: %.1f GiB | session=%08lx\n",
    static_cast<double>(cardBytes_) / (1024.0 * 1024.0 * 1024.0),
    static_cast<unsigned long>(sessionId_)
  );
  return true;
}

bool AgriEyeSdLogger::shouldSave(bool accepted, uint32_t sequence) const {
  return mounted_ && (
    !accepted || sequence % kAcceptedSamplingInterval == 0
  );
}

bool AgriEyeSdLogger::hasWriteBudget() {
  if (!mounted_) {
    return false;
  }
  // usedBytes() co chi phi I/O; chi kiem tra lai moi 64 anh.
  if ((savedCount_ & 0x3FU) != 0U) {
    return true;
  }
  const uint64_t total = SD_MMC.totalBytes();
  const uint64_t used = SD_MMC.usedBytes();
  return total > used && total - used >= kMinimumFreeBytes;
}

bool AgriEyeSdLogger::appendMetadata(
  const char *relativeImagePath,
  const AgriEyeSdSample &sample
) {
  File metadata = SD_MMC.open(kMetadataPath, FILE_APPEND);
  if (!metadata) {
    return false;
  }
  metadata.printf(
    "%08lx,%lu,%s,%s,%d,\"%s\",%.6f,%.6f,%.2f,%.2f,%.2f,%s,%s,\n",
    static_cast<unsigned long>(sessionId_),
    static_cast<unsigned long>(sample.sequence),
    relativeImagePath,
    sample.status == nullptr ? "unknown" : sample.status,
    sample.classId,
    sample.label == nullptr ? "" : sample.label,
    sample.confidence,
    sample.margin,
    sample.meanLuma,
    sample.lumaStdDev,
    sample.edgeMean,
    firmwareVersion_,
    modelSha256_
  );
  const bool ok = metadata.getWriteError() == 0;
  metadata.close();
  return ok;
}

bool AgriEyeSdLogger::saveJpeg(
  const uint8_t *jpeg,
  size_t jpegBytes,
  const AgriEyeSdSample &sample
) {
  if (jpeg == nullptr || jpegBytes == 0 || !hasWriteBudget()) {
    return false;
  }

  const char marker =
    strcmp(sample.status, "accepted_sample") == 0 ? 'A' :
    strcmp(sample.status, "quality_reject") == 0 ? 'Q' : 'L';
  char absolutePath[96] = {};
  char relativePath[80] = {};
  snprintf(
    relativePath, sizeof(relativePath),
    "images/%08lx_%08lu_%c.jpg",
    static_cast<unsigned long>(sessionId_),
    static_cast<unsigned long>(sample.sequence),
    marker
  );
  snprintf(absolutePath, sizeof(absolutePath), "/agrieye/%s", relativePath);
  if (SD_MMC.exists(absolutePath)) {
    Serial.printf("[SD] Bo qua ten trung: %s\n", absolutePath);
    return false;
  }

  File image = SD_MMC.open(absolutePath, FILE_WRITE);
  if (!image) {
    Serial.println("[SD] Khong tao duoc file JPEG.");
    return false;
  }
  const size_t written = image.write(jpeg, jpegBytes);
  const bool imageOk = written == jpegBytes && image.getWriteError() == 0;
  image.close();
  if (!imageOk) {
    SD_MMC.remove(absolutePath);
    Serial.println("[SD] Ghi JPEG khong day du; da xoa file hong.");
    return false;
  }
  if (!appendMetadata(relativePath, sample)) {
    SD_MMC.remove(absolutePath);
    Serial.println("[SD] Ghi metadata that bai; da xoa JPEG de giu tinh nhat quan.");
    return false;
  }

  ++savedCount_;
  Serial.printf("[SD] Da luu %s (%u byte).\n", relativePath, written);
  return true;
}

