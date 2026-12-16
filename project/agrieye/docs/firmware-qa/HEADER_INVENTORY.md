# AgriEye 3.4.0 source inventory

## ESP32-CAM

The [camera sketch](../../firmware/esp32-cam) uses the following components.

| File or group | Responsibility | Source |
| --- | --- | --- |
| AgriEyeSdLogger | One-bit SD_MMC, photo and metadata storage, quota | Project |
| agri_eye_model_config.h | Tensor dimensions, scales, thresholds | Notebook export |
| agri_eye_labels.h | 38 model labels | Notebook export |
| agri_eye_class_info_vi.h | Vietnamese plant and condition names | Project |
| agri_eye_model_data.h | Retained INT8 model | Notebook export |
| Chirale_TensorFlowLite and TensorFlow sources | Inference runtime | Third-party code in the full bundle |

Arduino, Wi-Fi, WebServer, camera, image conversion, heap, file system, and SD_MMC headers come from the ESP32 platform. The camera has no sensor receiver.

## NodeMCU-32S

Each [project driver](../../firmware/nodemcu-sensors) has a header and a matching C++ implementation.

| Module | Function |
| --- | --- |
| AgriEyeOledSH1106 | 128 × 64 framebuffer and address detection at 0x3C or 0x3D |
| LightSensorBH1750 | I2C reads, conversion to lux, reconnection |
| RainSensorMKE_S12 | GPIO35 sampling, filtering, calibration, wetness |
| SoilMoistureMKE_S13 | GPIO34 sampling, filtering, calibration, soil moisture |

The sketch coordinates the drivers. Arduino and Wire come from the board core. The sensor board uses neither a UART telemetry transmitter nor a web server. The original source checks covered driver interfaces, allowed includes, model hashes, SD policy, and the removal of networked sensor reporting. See [third-party notices](THIRD_PARTY_NOTICES.md).
