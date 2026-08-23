#pragma once

#include <Arduino.h>

struct AgriEyeSdSample {
  uint32_t sequence;
  const char *status;
  int classId;
  const char *label;
  float confidence;
  float margin;
  float meanLuma;
  float lumaStdDev;
  float edgeMean;
};

class AgriEyeSdLogger {
 public:
  bool begin(const char *firmwareVersion, const char *modelSha256);
  bool ready() const { return mounted_; }
  bool shouldSave(bool accepted, uint32_t sequence) const;
  bool saveJpeg(
    const uint8_t *jpeg,
    size_t jpegBytes,
    const AgriEyeSdSample &sample
  );
  uint64_t cardBytes() const { return cardBytes_; }
  uint32_t savedCount() const { return savedCount_; }

 private:
  static constexpr uint32_t kAcceptedSamplingInterval = 20;
  static constexpr uint64_t kMinimumFreeBytes = 64ULL * 1024ULL * 1024ULL;

  bool mounted_ = false;
  uint32_t sessionId_ = 0;
  uint32_t savedCount_ = 0;
  uint64_t cardBytes_ = 0;
  char firmwareVersion_[40] = {};
  char modelSha256_[65] = {};

  bool hasWriteBudget();
  bool appendMetadata(const char *relativeImagePath, const AgriEyeSdSample &sample);
};

