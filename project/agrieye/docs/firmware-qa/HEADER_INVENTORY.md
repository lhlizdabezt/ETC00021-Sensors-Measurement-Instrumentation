# Kiểm kê source và phụ thuộc — AgriEye 3.4.0

## ESP32-CAM

| Thành phần | Vai trò | Nguồn |
|---|---|---|
| `AgriEyeSdLogger.h/.cpp` | SD_MMC 1-bit, ảnh/metadata thực địa, quota | Dự án tự viết |
| `agri_eye_model_config.h` | Shape, quantization, reject thresholds | Notebook sinh |
| `agri_eye_labels.h` | 38 label model | Notebook sinh |
| `agri_eye_class_info_vi.h` | Tên cây/bệnh tiếng Việt | Dự án quản lý |
| `agri_eye_model_data.h` | Model INT8 nhúng | Notebook sinh |
| `Chirale_TensorFlowLite.h`, `src/tensorflow/**` | Runtime TinyML | Vendored, Apache-2.0 |

`Arduino.h`, `WiFi.h`, `WebServer.h`, `esp_camera.h`, `img_converters.h`, `esp_heap_caps.h`, `FS.h` và `SD_MMC.h` thuộc ESP32 board core/compiler. Không còn protocol/receiver cảm biến trong camera.

## NodeMCU-32S

| Header | Implementation | Ngoại vi/trách nhiệm |
|---|---|---|
| `AgriEyeOledSH1106.h` | `AgriEyeOledSH1106.cpp` | SH1106 128×64, framebuffer, dò 0x3C/0x3D |
| `LightSensorBH1750.h` | `LightSensorBH1750.cpp` | I²C, continuous high-resolution, raw→lux, reconnect |
| `RainSensorMKE_S12.h` | `RainSensorMKE_S12.cpp` | GPIO35 ADC, lọc, hiệu chuẩn, phần trăm ướt |
| `SoilMoistureMKE_S13.h` | `SoilMoistureMKE_S13.cpp` | GPIO34 ADC, lọc, hiệu chuẩn, phần trăm ẩm |

File `.ino` chỉ cấu hình và điều phối. `Arduino.h` và `Wire.h` thuộc board core. Không còn protocol/transmitter UART, Wi-Fi, HTTP hoặc DHT20.

## Kết luận chính sách

- Không cài thư viện ứng dụng/cảm biến từ Arduino Library Manager.
- Mỗi ngoại vi có module `.h/.cpp` riêng.
- Board core và compiler vẫn là điều kiện nền tảng; TFLM là mã bên thứ ba được vendor, không được tuyên bố là do nhóm tự viết.
- Self-test khóa allowlist include, driver contracts, model hash, SD policy và sự vắng mặt của telemetry/sensor web.
