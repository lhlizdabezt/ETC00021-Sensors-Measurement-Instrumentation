# Thành phần bên thứ ba — AgriEye 3.4.0

## TensorFlow Lite Micro / Chirale_TensorFlowLite

Firmware camera vendor TensorFlow Lite Micro và các phụ thuộc trong thư mục sketch để không cần Arduino Library Manager. Thành phần này không do nhóm tự viết. Giấy phép Apache 2.0 nằm tại `AgriEye_ESP32CAM_Portable/LICENSE_TENSORFLOW_LITE_APACHE_2.0.txt`.

## ESP32 Arduino board core và esp32-camera

`Arduino.h`, `Wire.h`, Wi-Fi, WebServer, camera, FS và SD_MMC thuộc ESP32 board core của Espressif. Chúng là nền tảng biên dịch, không phải thư viện cảm biến cài từ Library Manager.

## esptool

`flash_tool/esptool.exe` là esptool 5.3.1, được GUI gọi ngoại tuyến và kiểm SHA-256 trước khi nạp. Giấy phép nằm tại `flash_tool/LICENSE_ESPTOOL.txt`.

## Python/Tk, pyserial và PyInstaller

`AgriEye_Flasher_3.4.0.exe` được đóng gói từ Python 3.12, Tk/Tcl, pyserial 3.5 và PyInstaller 6.15.0. Đây là công cụ Windows, không được liên kết vào firmware ESP32. Source build nằm trong `flasher_source`.

## Source dự án tự viết

`AgriEyeOledSH1106.h/.cpp`, `LightSensorBH1750.h/.cpp`, `RainSensorMKE_S12.h/.cpp`, `SoilMoistureMKE_S13.h/.cpp` và `AgriEyeSdLogger.h/.cpp` là module dự án, không lấy từ Arduino Library Manager.
