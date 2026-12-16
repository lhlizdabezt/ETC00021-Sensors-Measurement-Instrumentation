# Third-party components in AgriEye 3.4.0

## TensorFlow Lite Micro and Chirale_TensorFlowLite

The full camera sketch bundles TensorFlow Lite Micro and its dependencies. The project team did not author this runtime. Its Apache 2.0 license is in [the camera directory](../../firmware/esp32-cam/LICENSE_TENSORFLOW_LITE_APACHE_2.0.txt).

## Arduino ESP32 core and esp32-camera

Espressif supplies the Arduino, Wire, Wi-Fi, WebServer, camera, FS, and SD_MMC components through the ESP32 platform. The project requires the board core. Its sensor drivers need no Library Manager installation.

## Desktop flashing tools

The Windows GUI checks the SHA-256 digest of esptool 5.3.1 before invoking it offline. The full package includes the executable and license in the flash_tool folder (LICENSE_ESPTOOL.txt).

AgriEye_Flasher_3.4.0.exe bundles Python 3.12, Tk/Tcl, pyserial 3.5, and PyInstaller 6.15.0. The build source is in flasher_source in the full package. These Windows tools run separately from the embedded firmware.

## Project code

The team wrote the AgriEyeOledSH1106, LightSensorBH1750, RainSensorMKE_S12, SoilMoistureMKE_S13, and AgriEyeSdLogger modules. See the [source inventory](HEADER_INVENTORY.md) and [academic notice](../../../../NOTICE.md).
