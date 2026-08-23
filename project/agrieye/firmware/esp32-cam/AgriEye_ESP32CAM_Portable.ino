/*
  AgriEye - ESP32-CAM AI-Thinker

  Chuc nang:
  - Chup anh OV2640.
  - Chup VGA, crop vuong o giua, resize bilinear ve RGB 96 x 96.
  - Chay model TinyPlantNetV2 full-INT8 bang TensorFlow Lite Micro.
  - Suy luan 1 frame theo yeu cau de uu tien live camera.
  - Truyen hinh anh truc tiep MJPEG tren cong 81.
  - Tra nhan goc, ten cay, benh/trang thai va do tin cay qua Web API.
  - Ghi hard-sample JPEG + metadata len the FAT32 bang SD_MMC 1-bit.

  Model duoc nhung trong agri_eye_model_data.h; the nho chi luu du lieu thuc dia.

  Khong can cai thu vien trong Arduino Library Manager.
  Ma nguon TensorFlow Lite Micro duoc dat trong thu muc src/ cua sketch.
  Cay header duoc dat kem trong sketch de Arduino tim thay moi include noi bo
  ma khong can thu vien cai ben ngoai.

  Cac header Arduino.h, WiFi.h, WebServer.h, esp_camera.h... thuoc
  ESP32 board core (nen tang bien dich), khong phai thu vien Library Manager.

  Board:
  - AI Thinker ESP32-CAM
  - Partition Scheme: Huge APP (3MB No OTA/1MB SPIFFS)
  - PSRAM: Enabled
*/

#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>

#include "esp_camera.h"
#include "esp_heap_caps.h"
#include "img_converters.h"

#include "Chirale_TensorFlowLite.h"
#include "tensorflow/lite/micro/micro_interpreter.h"
#include "tensorflow/lite/micro/micro_mutable_op_resolver.h"
#include "tensorflow/lite/schema/schema_generated.h"

#include <math.h>
#include <new>
#include <stdlib.h>
#include <string.h>

#include "agri_eye_labels.h"
#include "agri_eye_model_config.h"
#include "agri_eye_class_info_vi.h"
#include "agri_eye_model_data.h"
#include "AgriEyeSdLogger.h"

// ---------------------------------------------------------------------------
// Cau hinh mang
// ---------------------------------------------------------------------------

// Dien Wi-Fi cua ban vao hai dong duoi. Neu giu nguyen placeholder,
// ESP32-CAM se tao access point: AgriEye-CAM / agrieye2026.
constexpr char WIFI_SSID[] = "YOUR_WIFI_SSID";
constexpr char WIFI_PASSWORD[] = "YOUR_WIFI_PASSWORD";

constexpr char AP_SSID[] = "AgriEye-CAM";
constexpr char AP_PASSWORD[] = "CHANGE_ME_BEFORE_FLASHING";
constexpr char FIRMWARE_VERSION[] = "3.1.0-camera-ai-only";
constexpr char MODEL_SHA256[] =
  "9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609";
constexpr uint32_t WIFI_CONNECT_TIMEOUT_MS = 20000;
constexpr uint16_t STREAM_PORT = 81;
constexpr uint32_t STREAM_FRAME_INTERVAL_MS = 125;  // Toi da xap xi 8 FPS.
constexpr uint32_t CAMERA_LOCK_TIMEOUT_MS = 3000;
constexpr int CAMERA_AE_LEVEL = -1;
constexpr int CAMERA_JPEG_QUALITY = 10;  // So nho hon = JPEG it nen hon.
constexpr int INFERENCE_DISCARD_FRAMES = 1;

// Nguong gate co y dat rong de chi chan anh hong ro rang. Cac gia tri nay
// khong thay the viec hieu chuan tren anh chup tu dung module OV2640.
constexpr float MIN_CAPTURE_MEAN_LUMA = 18.0f;
constexpr float MAX_CAPTURE_MEAN_LUMA = 238.0f;
constexpr float MIN_CAPTURE_LUMA_STDDEV = 8.0f;
constexpr float MIN_CAPTURE_EDGE_MEAN = 2.2f;

WebServer server(80);
WiFiServer streamServer(STREAM_PORT);
char networkIp[16] = "0.0.0.0";

// ---------------------------------------------------------------------------
// Pin camera AI-Thinker ESP32-CAM
// ---------------------------------------------------------------------------

constexpr int PWDN_GPIO_NUM = 32;
constexpr int RESET_GPIO_NUM = -1;
constexpr int XCLK_GPIO_NUM = 0;
constexpr int SIOD_GPIO_NUM = 26;
constexpr int SIOC_GPIO_NUM = 27;

constexpr int Y9_GPIO_NUM = 35;
constexpr int Y8_GPIO_NUM = 34;
constexpr int Y7_GPIO_NUM = 39;
constexpr int Y6_GPIO_NUM = 36;
constexpr int Y5_GPIO_NUM = 21;
constexpr int Y4_GPIO_NUM = 19;
constexpr int Y3_GPIO_NUM = 18;
constexpr int Y2_GPIO_NUM = 5;
constexpr int VSYNC_GPIO_NUM = 25;
constexpr int HREF_GPIO_NUM = 23;
constexpr int PCLK_GPIO_NUM = 22;
constexpr int FLASH_LED_GPIO_NUM = 4;

bool cameraReady = false;
SemaphoreHandle_t cameraMutex = nullptr;
TaskHandle_t streamTaskHandle = nullptr;
uint8_t *streamJpegBuffer = nullptr;
size_t streamJpegCapacity = 0;
uint8_t *inferenceJpegBuffer = nullptr;
size_t inferenceJpegCapacity = 0;
size_t inferenceJpegBytes = 0;
uint32_t captureSequence = 0;
AgriEyeSdLogger sdLogger;

// ---------------------------------------------------------------------------
// TensorFlow Lite Micro
// ---------------------------------------------------------------------------

const tflite::Model *model = nullptr;
tflite::MicroMutableOpResolver<5> resolver;
tflite::MicroInterpreter *interpreter = nullptr;
TfLiteTensor *inputTensor = nullptr;
TfLiteTensor *outputTensor = nullptr;

uint8_t *tensorArena = nullptr;
size_t tensorArenaBytes = 0;
bool modelReady = false;

uint8_t *rgb888Buffer = nullptr;
size_t rgb888Capacity = 0;

struct CaptureQuality {
  float meanLuma;
  float lumaStdDev;
  float edgeMean;
};

struct InferenceResult {
  bool valid;
  bool accepted;
  uint32_t sequence;
  int classId;
  float confidence;
  char error[96];
};

InferenceResult lastInference = {
  false, false, 0, -1, 0.0f,
  "Chua co lan suy luan nao."
};

// ---------------------------------------------------------------------------
// Dashboard
// ---------------------------------------------------------------------------

static const char INDEX_HTML[] PROGMEM = R"HTML(
<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <meta name="theme-color" content="#eef3ef">
  <title>AgriEye Field Console</title>
  <style>
    :root {
      color-scheme: light;
      --field: #eef3ef;
      --paper: #fbfcfb;
      --ink: #16221a;
      --muted: #56645b;
      --line: #c4cec7;
      --camera: #0c1510;
      --leaf: #2ca66f;
      --leaf-hover: #238b5d;
      --leaf-pressed: #1d754f;
      --warn: #8a5100;
      --offline: #6d7770;
    }
    * { box-sizing: border-box; }
    html { background: var(--field); }
    body {
      margin: 0;
      background: var(--field);
      color: var(--ink);
      font-family: "Segoe UI", Arial, sans-serif;
      -webkit-tap-highlight-color: rgba(44, 166, 111, .22);
    }
    .skip {
      position: fixed;
      top: 8px;
      left: 8px;
      z-index: 10;
      padding: 8px 12px;
      border-radius: 4px;
      background: var(--ink);
      color: white;
      transform: translateY(-160%);
    }
    .skip:focus-visible { transform: translateY(0); outline: 3px solid white; }
    main {
      width: min(1040px, calc(100% - 24px));
      margin: 24px auto 40px;
    }
    header { margin-bottom: 16px; }
    h1 {
      margin: 0;
      font-size: clamp(28px, 5vw, 44px);
      font-weight: 600;
      letter-spacing: -0.035em;
      text-wrap: balance;
    }
    header p { margin: 6px 0 0; color: var(--muted); }
    .layout {
      display: grid;
      grid-template-columns: minmax(0, 1.65fr) minmax(260px, .85fr);
      gap: 16px;
      align-items: start;
    }
    .panel {
      min-width: 0;
      padding: 16px;
      border: 1px solid var(--line);
      border-radius: 12px;
      background: var(--paper);
    }
    .camera-wrap {
      position: relative;
      width: 100%;
      overflow: hidden;
      border-radius: 8px;
      background: var(--camera);
    }
    .camera {
      display: block;
      width: 100%;
      height: auto;
      aspect-ratio: 4 / 3;
      object-fit: contain;
    }
    .crop-guide {
      position: absolute;
      inset: 0 12.5%;
      border: 2px solid rgba(255, 255, 255, .92);
      box-shadow: 0 0 0 1px rgba(0, 0, 0, .46) inset;
      pointer-events: none;
    }
    .hint {
      margin: 9px 0 0;
      color: var(--muted);
      font-size: 14px;
    }
    button {
      width: 100%;
      min-height: 44px;
      margin-top: 14px;
      border: 0;
      border-radius: 6px;
      background: var(--leaf);
      color: #071d11;
      font: inherit;
      font-weight: 650;
      cursor: pointer;
      touch-action: manipulation;
    }
    button:hover { background: var(--leaf-hover); color: white; }
    button:active { background: var(--leaf-pressed); transform: translateY(1px); }
    button:focus-visible { outline: 3px solid var(--ink); outline-offset: 3px; }
    button:disabled { cursor: wait; opacity: .62; transform: none; }
    h2 { margin: 0 0 12px; font-size: 20px; font-weight: 600; }
    dl { margin: 0; }
    dt { margin-top: 12px; color: var(--muted); font-size: 13px; }
    dd {
      min-height: 24px;
      margin: 3px 0 0;
      font-size: 18px;
      font-weight: 600;
      overflow-wrap: anywhere;
    }
    code { font: 600 14px/1.45 Consolas, monospace; }
    #error { min-height: 20px; margin: 12px 0 0; color: var(--warn); }
    @media (max-width: 760px) {
      main { margin-top: 14px; }
      .layout { grid-template-columns: 1fr; }
    }
    @media (prefers-reduced-motion: reduce) {
      button:active { transform: none; }
      .skip { transform: none; position: absolute; clip-path: inset(50%); }
      .skip:focus-visible { clip-path: none; }
    }
  </style>
</head>
<body>
<a class="skip" href="#main">Đến nội dung chính</a>
<main id="main">
  <header>
    <h1>AgriEye Camera + AI</h1>
    <p>Nhận dạng cây và bệnh lá trực tiếp trên ESP32-CAM.</p>
  </header>
  <section class="layout">
    <div class="panel">
      <div class="camera-wrap">
        <img class="camera" src="/stream" width="640" height="480"
          alt="Camera trực tiếp từ ESP32-CAM OV2640" fetchpriority="high">
        <div class="crop-guide" aria-hidden="true"></div>
      </div>
      <p class="hint">Đặt một lá trong khung vuông, đủ sáng và giữ camera đứng yên.</p>
      <button id="inferButton" type="button">Nhận dạng AI</button>
      <p id="error" role="status" aria-live="polite"></p>
    </div>
    <aside class="panel" aria-label="Kết quả AI">
      <h2>Kết quả AI</h2>
      <dl id="result" aria-live="polite">
        <dt>Label gốc</dt>
        <dd><code id="label" translate="no">—</code></dd>
        <dt>Tên cây</dt>
        <dd id="plant">—</dd>
        <dt>Bệnh / trạng thái</dt>
        <dd id="condition">—</dd>
      </dl>
    </aside>
  </section>
</main>
<script>
const button = document.getElementById('inferButton');
const errorLine = document.getElementById('error');
async function infer() {
  button.disabled = true;
  button.textContent = 'Đang nhận dạng…';
  errorLine.textContent = '';
  try {
    const response = await fetch('/api/infer', {
      method: 'POST',
      cache: 'no-store'
    });
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || 'Không nhận dạng được.');
    const accepted = data.accepted === true;
    document.getElementById('label').textContent = accepted
      ? (data.label || '—')
      : ((data.label || 'Không xác định') + ' (tham khảo)');
    document.getElementById('plant').textContent = accepted
      ? (data.plant || '—')
      : 'Không đủ tin cậy';
    document.getElementById('condition').textContent = accepted
      ? (data.condition || '—')
      : 'Đưa lá vào khung, đủ sáng rồi thử lại';
    if (!accepted) {
      errorLine.textContent = 'Kết quả dưới ngưỡng tin cậy, chưa dùng để kết luận.';
    }
  } catch (error) {
    errorLine.textContent =
      (error && error.message ? error.message : 'Mất kết nối.') + ' Hãy thử lại.';
  } finally {
    button.disabled = false;
    button.textContent = 'Nhận dạng AI';
  }
}

button.addEventListener('click', infer);
</script>
</body>
</html>
)HTML";

// ---------------------------------------------------------------------------
// Ham tien ich
// ---------------------------------------------------------------------------

void setInferenceError(const char *message) {
  lastInference.valid = false;
  lastInference.accepted = false;
  snprintf(lastInference.error, sizeof(lastInference.error), "%s", message);
  Serial.printf("[AI] LOI: %s\n", lastInference.error);
}

bool tensorHasShape(const TfLiteTensor *tensor, int d0, int d1, int d2, int d3) {
  return tensor != nullptr && tensor->dims != nullptr &&
         tensor->dims->size == 4 &&
         tensor->dims->data[0] == d0 &&
         tensor->dims->data[1] == d1 &&
         tensor->dims->data[2] == d2 &&
         tensor->dims->data[3] == d3;
}

bool outputHasExpectedShape(const TfLiteTensor *tensor) {
  return tensor != nullptr && tensor->dims != nullptr &&
         tensor->dims->size == 2 &&
         tensor->dims->data[0] == 1 &&
         tensor->dims->data[1] == kAgriEyeClassCount;
}

String jsonEscape(const char *text) {
  String escaped;
  if (text == nullptr) {
    return escaped;
  }
  while (*text != '\0') {
    const char c = *text++;
    switch (c) {
      case '\\': escaped += F("\\\\"); break;
      case '"': escaped += F("\\\""); break;
      case '\n': escaped += F("\\n"); break;
      case '\r': escaped += F("\\r"); break;
      case '\t': escaped += F("\\t"); break;
      default:
        if (static_cast<uint8_t>(c) >= 0x20) {
          escaped += c;
        }
        break;
    }
  }
  return escaped;
}

String currentInferenceJson() {
  const int classId =
    (lastInference.classId >= 0 && lastInference.classId < kAgriEyeClassCount)
      ? lastInference.classId : 0;
  const char *label = kAgriEyeLabels[classId];
  const AgriEyeClassInfoVi *classInfo = &kAgriEyeClassInfoVi[classId];

  String json;
  json.reserve(416);
  json += F("{\"label\":\"");
  json += jsonEscape(label);
  json += F("\",\"plant\":\"");
  json += jsonEscape(classInfo->plant);
  json += F("\",\"condition\":\"");
  json += jsonEscape(classInfo->condition);
  json += F("\",\"confidence\":");
  json += String(lastInference.confidence, 6);
  json += F(",\"accepted\":");
  json += (lastInference.accepted ? F("true") : F("false"));
  json += F("}");
  return json;
}

String inferenceErrorJson() {
  String json;
  json.reserve(144);
  json += F("{\"error\":\"");
  json += jsonEscape(lastInference.error);
  json += F("\"}");
  return json;
}

void sendJson(int statusCode, const String &body) {
  server.sendHeader(F("Access-Control-Allow-Origin"), F("*"));
  server.sendHeader(F("Cache-Control"), F("no-store"));
  server.send(statusCode, F("application/json; charset=utf-8"), body);
}

// ---------------------------------------------------------------------------
// Khoi tao model
// ---------------------------------------------------------------------------

bool configureResolver() {
  if (resolver.AddConv2D() != kTfLiteOk) return false;
  if (resolver.AddDepthwiseConv2D() != kTfLiteOk) return false;
  if (resolver.AddMean() != kTfLiteOk) return false;
  if (resolver.AddFullyConnected() != kTfLiteOk) return false;
  if (resolver.AddSoftmax() != kTfLiteOk) return false;
  return true;
}

bool allocateInterpreterWithFallback() {
  constexpr size_t arenaCandidates[] = {
    kAgriEyeTensorArenaStartBytes,
    kAgriEyeTensorArenaStartBytes + 128U * 1024U,
    kAgriEyeTensorArenaStartBytes + 256U * 1024U,
    kAgriEyeTensorArenaStartBytes + 512U * 1024U
  };

  for (const size_t candidate : arenaCandidates) {
    Serial.printf("[AI] Thu tensor arena %u byte...\n",
                  static_cast<unsigned>(candidate));

    tensorArena = static_cast<uint8_t *>(
      heap_caps_malloc(candidate, MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT)
    );
    if (tensorArena == nullptr) {
      Serial.println("[AI] Khong cap phat duoc arena nay.");
      continue;
    }

    interpreter = new (std::nothrow)
      tflite::MicroInterpreter(model, resolver, tensorArena, candidate);

    if (interpreter != nullptr &&
        interpreter->AllocateTensors() == kTfLiteOk) {
      tensorArenaBytes = candidate;
      Serial.printf("[AI] AllocateTensors OK; arena da dung: %u byte.\n",
                    static_cast<unsigned>(interpreter->arena_used_bytes()));
      return true;
    }

    Serial.println("[AI] AllocateTensors that bai; tang arena.");
    delete interpreter;
    interpreter = nullptr;
    heap_caps_free(tensorArena);
    tensorArena = nullptr;
  }
  return false;
}

bool initModel() {
  if (!psramFound()) {
    setInferenceError("Khong phat hien PSRAM. Hay bat PSRAM va kiem tra bo mach.");
    return false;
  }

  model = tflite::GetModel(g_agri_eye_model);
  if (model == nullptr || model->version() != TFLITE_SCHEMA_VERSION) {
    setInferenceError("Schema TFLite cua model khong tuong thich runtime.");
    return false;
  }

  if (!configureResolver()) {
    setInferenceError("Khong dang ky duoc day du 5 toan tu TFLite Micro.");
    return false;
  }

  if (!allocateInterpreterWithFallback()) {
    setInferenceError("AllocateTensors that bai voi moi muc arena theo contract.");
    return false;
  }

  inputTensor = interpreter->input(0);
  outputTensor = interpreter->output(0);

  const bool inputContract =
    inputTensor != nullptr &&
    inputTensor->type == kTfLiteInt8 &&
    tensorHasShape(inputTensor, 1, kAgriEyeInputHeight,
                   kAgriEyeInputWidth, kAgriEyeInputChannels) &&
    fabsf(inputTensor->params.scale - kAgriEyeInputScale) < 1.0e-6f &&
    inputTensor->params.zero_point == kAgriEyeInputZeroPoint;

  const bool outputContract =
    outputTensor != nullptr &&
    outputTensor->type == kTfLiteInt8 &&
    outputHasExpectedShape(outputTensor) &&
    fabsf(outputTensor->params.scale - kAgriEyeOutputScale) < 1.0e-9f &&
    outputTensor->params.zero_point == kAgriEyeOutputZeroPoint;

  if (!inputContract || !outputContract) {
    setInferenceError("Tensor input/output khong khop manifest Kaggle.");
    return false;
  }

  Serial.printf("[AI] Model: %u byte, input 1x96x96x3 INT8, output 38 INT8.\n",
                static_cast<unsigned>(g_agri_eye_model_len));
  Serial.printf("[AI] PSRAM con lai: %u byte.\n",
                static_cast<unsigned>(ESP.getFreePsram()));
  modelReady = true;
  return true;
}

// ---------------------------------------------------------------------------
// Camera va tien xu ly anh
// ---------------------------------------------------------------------------

bool initCamera() {
  cameraMutex = xSemaphoreCreateMutex();
  if (cameraMutex == nullptr) {
    Serial.println("[CAM] Khong tao duoc camera mutex.");
    return false;
  }

  camera_config_t config = {};
  config.ledc_channel = LEDC_CHANNEL_0;
  config.ledc_timer = LEDC_TIMER_0;
  config.pin_d0 = Y2_GPIO_NUM;
  config.pin_d1 = Y3_GPIO_NUM;
  config.pin_d2 = Y4_GPIO_NUM;
  config.pin_d3 = Y5_GPIO_NUM;
  config.pin_d4 = Y6_GPIO_NUM;
  config.pin_d5 = Y7_GPIO_NUM;
  config.pin_d6 = Y8_GPIO_NUM;
  config.pin_d7 = Y9_GPIO_NUM;
  config.pin_xclk = XCLK_GPIO_NUM;
  config.pin_pclk = PCLK_GPIO_NUM;
  config.pin_vsync = VSYNC_GPIO_NUM;
  config.pin_href = HREF_GPIO_NUM;
  config.pin_sccb_sda = SIOD_GPIO_NUM;
  config.pin_sccb_scl = SIOC_GPIO_NUM;
  config.pin_pwdn = PWDN_GPIO_NUM;
  config.pin_reset = RESET_GPIO_NUM;
  config.xclk_freq_hz = 20000000;
  config.pixel_format = PIXFORMAT_JPEG;
  // VGA cho phep vung crop trung tam giu nhieu chi tiet la/benh hon truoc
  // khi ha mau ve tensor 96 x 96. PSRAM la bat buoc cho cau hinh nay.
  config.frame_size = FRAMESIZE_VGA;  // 640 x 480
  config.jpeg_quality = CAMERA_JPEG_QUALITY;
  config.fb_count = 2;
  config.grab_mode = CAMERA_GRAB_LATEST;
  config.fb_location = CAMERA_FB_IN_PSRAM;

  const esp_err_t error = esp_camera_init(&config);
  if (error != ESP_OK) {
    Serial.printf("[CAM] esp_camera_init loi 0x%x.\n", error);
    vSemaphoreDelete(cameraMutex);
    cameraMutex = nullptr;
    return false;
  }

  sensor_t *sensor = esp_camera_sensor_get();
  if (sensor != nullptr) {
    sensor->set_framesize(sensor, FRAMESIZE_VGA);
    sensor->set_quality(sensor, CAMERA_JPEG_QUALITY);
    sensor->set_whitebal(sensor, 1);
    sensor->set_awb_gain(sensor, 1);
    sensor->set_exposure_ctrl(sensor, 1);
    sensor->set_gain_ctrl(sensor, 1);
    sensor->set_brightness(sensor, 0);
    sensor->set_contrast(sensor, 1);
    sensor->set_saturation(sensor, 0);
    sensor->set_bpc(sensor, 1);
    sensor->set_wpc(sensor, 1);
    sensor->set_raw_gma(sensor, 1);
    sensor->set_lenc(sensor, 1);
    if (sensor->set_ae_level(sensor, CAMERA_AE_LEVEL) != 0) {
      Serial.println("[CAM] Canh bao: OV2640 khong nhan muc bu sang mac dinh.");
    }
  }

  pinMode(FLASH_LED_GPIO_NUM, OUTPUT);
  digitalWrite(FLASH_LED_GPIO_NUM, LOW);

  // Bo qua cac frame dau de auto exposure/white balance on dinh.
  for (int i = 0; i < 8; ++i) {
    camera_fb_t *frame = esp_camera_fb_get();
    if (frame != nullptr) {
      esp_camera_fb_return(frame);
    }
    delay(80);
  }

  cameraReady = true;
  Serial.printf(
    "[CAM] OV2640 san sang: 640x480 JPEG, AE level=%d, 2 frame buffer.\n",
    CAMERA_AE_LEVEL
  );
  return true;
}

bool ensureRgb888Capacity(size_t requiredBytes) {
  if (rgb888Buffer != nullptr && rgb888Capacity >= requiredBytes) {
    return true;
  }
  if (rgb888Buffer != nullptr) {
    heap_caps_free(rgb888Buffer);
    rgb888Buffer = nullptr;
    rgb888Capacity = 0;
  }
  rgb888Buffer = static_cast<uint8_t *>(
    heap_caps_malloc(requiredBytes, MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT)
  );
  if (rgb888Buffer == nullptr) {
    return false;
  }
  rgb888Capacity = requiredBytes;
  return true;
}

bool lockCamera(uint32_t timeoutMs = CAMERA_LOCK_TIMEOUT_MS) {
  return cameraMutex != nullptr &&
         xSemaphoreTake(cameraMutex, pdMS_TO_TICKS(timeoutMs)) == pdTRUE;
}

void unlockCamera() {
  if (cameraMutex != nullptr) {
    xSemaphoreGive(cameraMutex);
  }
}

bool ensurePsramJpegCapacity(
  uint8_t *&buffer,
  size_t &capacity,
  size_t requiredBytes
) {
  if (buffer != nullptr && capacity >= requiredBytes) {
    return true;
  }

  size_t newCapacity =
    ((requiredBytes + 16383U) / 16384U) * 16384U;
  if (newCapacity < 65536U) {
    newCapacity = 65536U;
  }
  if (newCapacity > 256U * 1024U) {
    return false;
  }

  uint8_t *newBuffer = static_cast<uint8_t *>(
    heap_caps_malloc(newCapacity, MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT)
  );
  if (newBuffer == nullptr) {
    return false;
  }

  if (buffer != nullptr) {
    heap_caps_free(buffer);
  }
  buffer = newBuffer;
  capacity = newCapacity;
  return true;
}

bool ensureStreamJpegCapacity(size_t requiredBytes) {
  return ensurePsramJpegCapacity(
    streamJpegBuffer, streamJpegCapacity, requiredBytes
  );
}

bool ensureInferenceJpegCapacity(size_t requiredBytes) {
  return ensurePsramJpegCapacity(
    inferenceJpegBuffer, inferenceJpegCapacity, requiredBytes
  );
}

uint8_t bilinearBgrChannel(
  const uint8_t *image,
  int width,
  int x0,
  int x1,
  int y0,
  int y1,
  uint32_t wx,
  uint32_t wy,
  int bgrChannel
) {
  constexpr uint32_t one = 65536U;
  const uint8_t p00 = image[(y0 * width + x0) * 3 + bgrChannel];
  const uint8_t p10 = image[(y0 * width + x1) * 3 + bgrChannel];
  const uint8_t p01 = image[(y1 * width + x0) * 3 + bgrChannel];
  const uint8_t p11 = image[(y1 * width + x1) * 3 + bgrChannel];

  const uint64_t top =
    static_cast<uint64_t>(p00) * (one - wx) +
    static_cast<uint64_t>(p10) * wx;
  const uint64_t bottom =
    static_cast<uint64_t>(p01) * (one - wx) +
    static_cast<uint64_t>(p11) * wx;
  const uint64_t mixed =
    top * (one - wy) + bottom * wy;

  return static_cast<uint8_t>((mixed + (1ULL << 31)) >> 32);
}

uint8_t sampledLuma(const uint8_t *image, int width, int x, int y) {
  const size_t base = (static_cast<size_t>(y) * width + x) * 3U;
  const uint32_t blue = image[base];
  const uint32_t green = image[base + 1U];
  const uint32_t red = image[base + 2U];
  return static_cast<uint8_t>((29U * blue + 150U * green + 77U * red + 128U) >> 8);
}

bool evaluateCaptureQuality(
  const uint8_t *image,
  int width,
  int height,
  CaptureQuality &quality
) {
  if (image == nullptr || width < 32 || height < 32) {
    setInferenceError("Frame qua nho de kiem tra chat luong.");
    return false;
  }

  const int cropSize = min(width, height);
  const int offsetX = (width - cropSize) / 2;
  const int offsetY = (height - cropSize) / 2;
  const int sampleStep = max(4, cropSize / 64);
  const int right = offsetX + cropSize - sampleStep;
  const int bottom = offsetY + cropSize - sampleStep;

  uint64_t sum = 0;
  uint64_t sumSquares = 0;
  uint64_t edgeSum = 0;
  uint32_t sampleCount = 0;
  uint32_t edgeCount = 0;

  for (int y = offsetY; y < bottom; y += sampleStep) {
    for (int x = offsetX; x < right; x += sampleStep) {
      const uint8_t center = sampledLuma(image, width, x, y);
      const uint8_t horizontal = sampledLuma(image, width, x + sampleStep, y);
      const uint8_t vertical = sampledLuma(image, width, x, y + sampleStep);
      sum += center;
      sumSquares += static_cast<uint32_t>(center) * center;
      edgeSum += abs(static_cast<int>(center) - static_cast<int>(horizontal));
      edgeSum += abs(static_cast<int>(center) - static_cast<int>(vertical));
      ++sampleCount;
      edgeCount += 2;
    }
  }

  if (sampleCount == 0 || edgeCount == 0) {
    setInferenceError("Khong lay duoc mau de kiem tra anh.");
    return false;
  }

  quality.meanLuma = static_cast<float>(sum) / sampleCount;
  const float meanSquare = static_cast<float>(sumSquares) / sampleCount;
  const float variance = max(0.0f, meanSquare - quality.meanLuma * quality.meanLuma);
  quality.lumaStdDev = sqrtf(variance);
  quality.edgeMean = static_cast<float>(edgeSum) / edgeCount;

  Serial.printf(
    "[CAM] quality luma=%.1f contrast=%.1f edge=%.1f\n",
    quality.meanLuma,
    quality.lumaStdDev,
    quality.edgeMean
  );

  if (quality.meanLuma < MIN_CAPTURE_MEAN_LUMA) {
    setInferenceError("Anh qua toi; tang anh sang roi chup lai.");
    return false;
  }
  if (quality.meanLuma > MAX_CAPTURE_MEAN_LUMA) {
    setInferenceError("Anh bi chay sang; giam den hoac tranh phan xa.");
    return false;
  }
  if (quality.lumaStdDev < MIN_CAPTURE_LUMA_STDDEV) {
    setInferenceError("Anh thieu tuong phan; dua la vao khung va doi anh sang.");
    return false;
  }
  if (quality.edgeMean < MIN_CAPTURE_EDGE_MEAN) {
    setInferenceError("Anh co the bi mo; chinh focus ong kinh roi thu lai.");
    return false;
  }
  return true;
}

bool fillInputFromRgb888(const uint8_t *image, int width, int height) {
  if (inputTensor == nullptr || inputTensor->data.int8 == nullptr ||
      width < 2 || height < 2) {
    return false;
  }

  const int cropSize = min(width, height);
  const int offsetX = (width - cropSize) / 2;
  const int offsetY = (height - cropSize) / 2;
  constexpr int outputW = kAgriEyeInputWidth;
  constexpr int outputH = kAgriEyeInputHeight;

  for (int outY = 0; outY < outputH; ++outY) {
    const uint32_t yFixed = static_cast<uint32_t>(
      (static_cast<uint64_t>(outY) * (cropSize - 1) << 16) /
      (outputH - 1)
    );
    const int y0 = offsetY + static_cast<int>(yFixed >> 16);
    const int y1 = min(y0 + 1, offsetY + cropSize - 1);
    const uint32_t wy = yFixed & 0xFFFFU;

    for (int outX = 0; outX < outputW; ++outX) {
      const uint32_t xFixed = static_cast<uint32_t>(
        (static_cast<uint64_t>(outX) * (cropSize - 1) << 16) /
        (outputW - 1)
      );
      const int x0 = offsetX + static_cast<int>(xFixed >> 16);
      const int x1 = min(x0 + 1, offsetX + cropSize - 1);
      const uint32_t wx = xFixed & 0xFFFFU;

      const int outputBase = (outY * outputW + outX) * 3;

      // fmt2rgb888 cua esp32-camera tra du lieu theo thu tu B, G, R.
      // Model Kaggle nhan R, G, B, nen dao kenh 2, 1, 0 tai day.
      for (int rgbChannel = 0; rgbChannel < 3; ++rgbChannel) {
        const int bgrChannel = 2 - rgbChannel;
        const uint8_t pixel = bilinearBgrChannel(
          image, width, x0, x1, y0, y1, wx, wy, bgrChannel
        );

        // Dung dung scale/zero-point do notebook xuat, khong gia dinh -128.
        inputTensor->data.int8[outputBase + rgbChannel] =
          AgriEyeQuantizeRgb(pixel);
      }
    }
    if ((outY & 0x0F) == 0) {
      yield();
    }
  }
  return true;
}

bool captureAndPreprocess(CaptureQuality &captureQuality) {
  inferenceJpegBytes = 0;
  if (!lockCamera()) {
    setInferenceError("Camera dang ban; khong lay duoc quyen chup trong 3 giay.");
    return false;
  }

  // Bo frame dang nam trong queue sau khi stream vua nhan mutex. Frame tiep
  // theo phan anh dieu kien anh sang gan thoi diem bam nut hon.
  for (int i = 0; i < INFERENCE_DISCARD_FRAMES; ++i) {
    camera_fb_t *staleFrame = esp_camera_fb_get();
    if (staleFrame != nullptr) {
      esp_camera_fb_return(staleFrame);
    }
  }

  camera_fb_t *frame = esp_camera_fb_get();
  if (frame == nullptr) {
    unlockCamera();
    setInferenceError("Khong lay duoc frame tu OV2640.");
    return false;
  }
  ++captureSequence;
  const size_t rgbBytes =
    static_cast<size_t>(frame->width) *
    static_cast<size_t>(frame->height) * 3U;

  if (!ensureRgb888Capacity(rgbBytes)) {
    esp_camera_fb_return(frame);
    unlockCamera();
    setInferenceError("Khong cap phat duoc buffer RGB888 trong PSRAM.");
    return false;
  }

  if (sdLogger.ready() && ensureInferenceJpegCapacity(frame->len)) {
    memcpy(inferenceJpegBuffer, frame->buf, frame->len);
    inferenceJpegBytes = frame->len;
  }

  const bool decoded = fmt2rgb888(
    frame->buf, frame->len, frame->format, rgb888Buffer
  );
  const int frameWidth = frame->width;
  const int frameHeight = frame->height;
  esp_camera_fb_return(frame);
  unlockCamera();

  if (!decoded) {
    setInferenceError("Giai ma JPEG sang RGB888 that bai.");
    return false;
  }

  captureQuality = {};
  if (!evaluateCaptureQuality(
        rgb888Buffer, frameWidth, frameHeight, captureQuality
      )) {
    const AgriEyeSdSample sample = {
      captureSequence, "quality_reject", -1, "", 0.0f, 0.0f,
      captureQuality.meanLuma, captureQuality.lumaStdDev, captureQuality.edgeMean
    };
    sdLogger.saveJpeg(inferenceJpegBuffer, inferenceJpegBytes, sample);
    return false;
  }

  if (!fillInputFromRgb888(rgb888Buffer, frameWidth, frameHeight)) {
    setInferenceError("Crop/resize/quantize anh that bai.");
    return false;
  }

  return true;
}

bool runInference() {
  if (!cameraReady || !modelReady || interpreter == nullptr) {
    setInferenceError("Camera hoac model chua san sang.");
    return false;
  }

  CaptureQuality captureQuality = {};
  if (!captureAndPreprocess(captureQuality)) {
    return false;
  }

  if (interpreter->Invoke() != kTfLiteOk) {
    setInferenceError("interpreter.Invoke() that bai.");
    return false;
  }

  int top1Id = -1;
  int top2Id = -1;
  float top1 = -1.0f;
  float top2 = -1.0f;

  for (int classId = 0; classId < kAgriEyeClassCount; ++classId) {
    const float probability = max(
      0.0f,
      AgriEyeDequantizeProbability(outputTensor->data.int8[classId])
    );

    if (probability > top1) {
      top2 = top1;
      top2Id = top1Id;
      top1 = probability;
      top1Id = classId;
    } else if (probability > top2) {
      top2 = probability;
      top2Id = classId;
    }
  }

  if (top1Id < 0 || top2Id < 0) {
    setInferenceError("Model khong tra duoc ket qua hop le.");
    return false;
  }

  const float margin = max(0.0f, top1 - top2);
  lastInference.valid = true;
  lastInference.sequence += 1;
  lastInference.classId = top1Id;
  lastInference.confidence = max(0.0f, top1);
  lastInference.accepted =
    lastInference.confidence >= kAgriEyeConfidenceThreshold &&
    margin >= kAgriEyeMarginThreshold;
  lastInference.error[0] = '\0';

  if (sdLogger.shouldSave(lastInference.accepted, captureSequence)) {
    const AgriEyeSdSample sample = {
      captureSequence,
      lastInference.accepted ? "accepted_sample" : "low_confidence",
      top1Id,
      kAgriEyeLabels[top1Id],
      lastInference.confidence,
      margin,
      captureQuality.meanLuma,
      captureQuality.lumaStdDev,
      captureQuality.edgeMean
    };
    sdLogger.saveJpeg(inferenceJpegBuffer, inferenceJpegBytes, sample);
  }

  Serial.println();
  Serial.printf(
    "[AI] #%u %s\n",
    static_cast<unsigned>(lastInference.sequence),
    lastInference.accepted ? "ACCEPTED" : "LOW_CONFIDENCE"
  );
  Serial.printf(
    "[AI] Top-1: %d | %s | %.2f%%\n",
    top1Id,
    kAgriEyeLabels[top1Id],
    lastInference.confidence * 100.0f
  );
  Serial.printf(
    "[AI] Top-2: %d | %s | %.2f%% | Margin: %.2f%%\n",
    top2Id,
    kAgriEyeLabels[top2Id],
    max(0.0f, top2) * 100.0f,
    margin * 100.0f
  );
  Serial.printf(
    "[AI] Cay: %s | Benh/trang thai: %s\n",
    kAgriEyeClassInfoVi[top1Id].plant,
    kAgriEyeClassInfoVi[top1Id].condition
  );
  return true;
}

// ---------------------------------------------------------------------------
// Wi-Fi va HTTP
// ---------------------------------------------------------------------------

bool hasConfiguredWifi() {
  return strlen(WIFI_SSID) > 0 &&
         strcmp(WIFI_SSID, "YOUR_WIFI_SSID") != 0;
}

void storeNetworkIp(const IPAddress &address) {
  snprintf(
    networkIp,
    sizeof(networkIp),
    "%u.%u.%u.%u",
    static_cast<unsigned>(address[0]),
    static_cast<unsigned>(address[1]),
    static_cast<unsigned>(address[2]),
    static_cast<unsigned>(address[3])
  );
}

void startAccessPoint() {
  WiFi.disconnect(true);
  delay(100);
  WiFi.mode(WIFI_AP);
  if (!WiFi.softAP(AP_SSID, AP_PASSWORD)) {
    strlcpy(networkIp, "0.0.0.0", sizeof(networkIp));
    Serial.println("[NET] Tao access point that bai.");
    return;
  }
  storeNetworkIp(WiFi.softAPIP());
  Serial.printf("[NET] AP: %s / %s\n", AP_SSID, AP_PASSWORD);
  Serial.printf("[NET] Mo http://%s\n", networkIp);
}

void startNetwork() {
  if (!hasConfiguredWifi()) {
    startAccessPoint();
    return;
  }

  WiFi.mode(WIFI_STA);
  WiFi.setSleep(false);
  WiFi.setHostname("agrieye-cam");
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.printf("[NET] Dang ket noi %s", WIFI_SSID);

  const uint32_t startedAt = millis();
  while (WiFi.status() != WL_CONNECTED &&
         millis() - startedAt < WIFI_CONNECT_TIMEOUT_MS) {
    delay(300);
    Serial.print('.');
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    storeNetworkIp(WiFi.localIP());
    Serial.printf("[NET] Mo http://%s\n", networkIp);
  } else {
    Serial.println("[NET] Wi-Fi that bai; chuyen sang access point.");
    startAccessPoint();
  }
}

bool writeAllToClient(
  WiFiClient &client,
  const uint8_t *data,
  size_t length,
  uint32_t timeoutMs = 2500
) {
  size_t totalWritten = 0;
  uint32_t lastProgressMs = millis();

  while (totalWritten < length && client.connected()) {
    size_t chunkBytes = length - totalWritten;
    if (chunkBytes > 1024U) {
      chunkBytes = 1024U;
    }

    const size_t written =
      client.write(data + totalWritten, chunkBytes);
    if (written > 0) {
      totalWritten += written;
      lastProgressMs = millis();
    } else {
      if (millis() - lastProgressMs >= timeoutMs) {
        break;
      }
      vTaskDelay(pdMS_TO_TICKS(2));
    }
  }
  return totalWritten == length;
}

bool writeTextToClient(WiFiClient &client, const char *text) {
  return writeAllToClient(
    client,
    reinterpret_cast<const uint8_t *>(text),
    strlen(text)
  );
}

bool readStreamRequest(
  WiFiClient &client,
  char *requestLine,
  size_t requestCapacity
) {
  if (requestLine == nullptr || requestCapacity < 2) {
    return false;
  }
  const uint32_t startedAt = millis();
  while (client.connected() && !client.available() &&
         millis() - startedAt < 1800U) {
    vTaskDelay(pdMS_TO_TICKS(2));
  }
  if (!client.available()) {
    return false;
  }

  client.setTimeout(1000);
  size_t requestLength = client.readBytesUntil(
    '\n',
    requestLine,
    requestCapacity - 1
  );
  requestLine[requestLength] = '\0';
  while (requestLength > 0 &&
         (requestLine[requestLength - 1] == '\r' ||
          requestLine[requestLength - 1] == ' ')) {
    requestLine[--requestLength] = '\0';
  }

  char headerLine[192];
  for (int headerIndex = 0;
       headerIndex < 24 && client.connected();
       ++headerIndex) {
    const size_t headerLength = client.readBytesUntil(
      '\n',
      headerLine,
      sizeof(headerLine) - 1
    );
    headerLine[headerLength] = '\0';
    if (headerLength == 0 ||
        (headerLength == 1 && headerLine[0] == '\r')) {
      break;
    }
  }
  return requestLength > 0;
}

void serveMjpegClient(WiFiClient &client) {
  char requestLine[96];
  if (!readStreamRequest(client, requestLine, sizeof(requestLine))) {
    return;
  }

  if (strncmp(requestLine, "GET /stream", 11) != 0) {
    writeTextToClient(
      client,
      "HTTP/1.1 404 Not Found\r\n"
      "Content-Type: text/plain; charset=utf-8\r\n"
      "Connection: close\r\n\r\n"
      "Mo /stream de xem camera AgriEye.\r\n"
    );
    return;
  }

  if (!writeTextToClient(
        client,
        "HTTP/1.1 200 OK\r\n"
        "Content-Type: multipart/x-mixed-replace; boundary=frame\r\n"
        "Cache-Control: no-store, no-cache, must-revalidate\r\n"
        "Pragma: no-cache\r\n"
        "Access-Control-Allow-Origin: *\r\n"
        "Connection: close\r\n\r\n"
      )) {
    return;
  }

  static const char FRAME_BOUNDARY[] = "\r\n--frame\r\n";

  while (client.connected()) {
    const uint32_t frameStartedAt = millis();
    size_t jpegBytes = 0;

    if (cameraReady && lockCamera(1200)) {
      camera_fb_t *frame = esp_camera_fb_get();
      if (frame != nullptr && frame->format == PIXFORMAT_JPEG &&
          ensureStreamJpegCapacity(frame->len)) {
        jpegBytes = frame->len;
        memcpy(streamJpegBuffer, frame->buf, jpegBytes);
      }
      if (frame != nullptr) {
        esp_camera_fb_return(frame);
      }
      unlockCamera();
    }

    if (jpegBytes == 0) {
      vTaskDelay(pdMS_TO_TICKS(40));
      continue;
    }

    char partHeader[96];
    const int headerBytes = snprintf(
      partHeader,
      sizeof(partHeader),
      "Content-Type: image/jpeg\r\n"
      "Content-Length: %u\r\n\r\n",
      static_cast<unsigned>(jpegBytes)
    );

    const bool sent =
      writeTextToClient(client, FRAME_BOUNDARY) &&
      headerBytes > 0 &&
      writeAllToClient(
        client,
        reinterpret_cast<const uint8_t *>(partHeader),
        static_cast<size_t>(headerBytes)
      ) &&
      writeAllToClient(client, streamJpegBuffer, jpegBytes);

    if (!sent) {
      break;
    }


    const uint32_t elapsedMs = millis() - frameStartedAt;
    if (elapsedMs < STREAM_FRAME_INTERVAL_MS) {
      vTaskDelay(pdMS_TO_TICKS(STREAM_FRAME_INTERVAL_MS - elapsedMs));
    } else {
      taskYIELD();
    }
  }
}

void streamServerTask(void *parameter) {
  (void)parameter;
  for (;;) {
    WiFiClient client = streamServer.accept();
    if (!client) {
      vTaskDelay(pdMS_TO_TICKS(10));
      continue;
    }

    client.setNoDelay(true);
    serveMjpegClient(client);
    client.stop();
    vTaskDelay(pdMS_TO_TICKS(10));
  }
}

bool startStreamServer() {
  if (!cameraReady || cameraMutex == nullptr) {
    Serial.println("[STREAM] Camera chua san sang; khong mo MJPEG.");
    return false;
  }

  streamServer.begin();
  streamServer.setNoDelay(true);
  const BaseType_t created = xTaskCreatePinnedToCore(
    streamServerTask,
    "agrieye_mjpeg",
    8192,
    nullptr,
    1,
    &streamTaskHandle,
    0
  );
  if (created != pdPASS) {
    Serial.println("[STREAM] Khong tao duoc task MJPEG.");
    return false;
  }

  Serial.printf(
    "[STREAM] Live camera: http://%s:%u/stream (toi da xap xi 8 FPS)\n",
    networkIp,
    static_cast<unsigned>(STREAM_PORT)
  );
  return true;
}

void handleStreamRedirect() {
  String target;
  target.reserve(48);
  target += F("http://");
  target += networkIp;
  target += ':';
  target += STREAM_PORT;
  target += F("/stream");
  server.sendHeader(F("Location"), target, true);
  server.send(
    302,
    F("text/plain; charset=utf-8"),
    F("Chuyen sang cong live camera 81.")
  );
}

void handleRoot() {
  server.sendHeader(F("Cache-Control"), F("no-store"));
  server.send_P(200, PSTR("text/html; charset=utf-8"), INDEX_HTML);
}

void handleInference() {
  const bool ok = runInference();
  sendJson(
    ok ? 200 : 503,
    ok ? currentInferenceJson() : inferenceErrorJson()
  );
}

void handleNotFound() {
  sendJson(404, F("{\"ok\":false,\"error\":\"Khong tim thay endpoint.\"}"));
}

void startWebServer() {
  server.on("/", HTTP_GET, handleRoot);
  server.on("/api/infer", HTTP_POST, handleInference);
  server.on("/stream", HTTP_GET, handleStreamRedirect);
  server.onNotFound(handleNotFound);
  server.begin();
  Serial.println("[HTTP] WebServer da khoi dong.");
}

// ---------------------------------------------------------------------------
// Arduino entry points
// ---------------------------------------------------------------------------

void setup() {
  Serial.begin(115200);
  Serial.setDebugOutput(false);
  delay(1200);

  Serial.println();
  Serial.println("================================================");
  Serial.println(" AgriEye ESP32-CAM - Live MJPEG + TinyPlantNetV2 INT8");
  Serial.println("================================================");
  Serial.printf("[SYS] Firmware: %s\n", FIRMWARE_VERSION);
  Serial.printf("[SYS] Flash: %u byte | PSRAM: %u byte\n",
                static_cast<unsigned>(ESP.getFlashChipSize()),
                static_cast<unsigned>(ESP.getPsramSize()));

  const bool cameraOk = initCamera();
  const bool modelOk = initModel();
  const bool storageOk = sdLogger.begin(FIRMWARE_VERSION, MODEL_SHA256);
  startNetwork();
  startWebServer();

  if (cameraOk && modelOk) {
    Serial.println("[SYS] AI san sang; chi suy luan khi bam nut tren web.");
  } else {
    Serial.println("[SYS] Firmware dang chay che do chan doan; xem loi o tren.");
  }
  Serial.printf(
    "[SYS] SD field logger: %s\n",
    storageOk ? "READY" : "DISABLED"
  );

  if (cameraOk) {
    startStreamServer();
  }
}

void loop() {
  server.handleClient();
  delay(2);
}
