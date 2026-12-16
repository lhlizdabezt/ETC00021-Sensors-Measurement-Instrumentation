# AgriEye 3.4.0 setup and operation

The ESP32-CAM serves video, runs on-demand classification, and logs selected images to microSD. The NodeMCU-32S handles soil, rain, and light readings independently. Readings appear on the OLED only. The two boards do not need a UART link.

## 1. Select the firmware

The [original course package](https://github.com/lhlizdabezt/ETC00021-Sensors-Measurement-Instrumentation/releases/download/v1.0.0/AgriEye_v3.4.0_complete_QA_bundle.zip) includes both prebuilt binaries, the Windows flasher, and the full camera dependencies. The public source tree contains the application files for inspection. The [QA record](QA_REPORT.md) lists the build settings.

For a custom build, configure the camera sketch locally. Set a unique access point password and, if needed, the station network credentials. Leave the station SSID placeholder in place for access point mode. Keep credentials and serial logs private. Changes to a sketch do not affect a prebuilt binary. The bundled utility checks the original binary digests.

For the original offline demonstration, extract the entire archive before opening AgriEye_Flasher_3.4.0.exe. Wait for the package check to pass, connect only the target board, and choose its actual COM port in Device Manager. Run the connection check, confirm the board identity, and start flash and verification. Leave the cable connected through verification.

To enter the ESP32-CAM bootloader, connect IO0 to GND and press RESET. After flashing, remove the connection and press RESET again. The NodeMCU board normally resets automatically. If needed, hold BOOT while pressing and releasing EN. If the port is busy, close the serial monitor. Check the data cable, common ground, stable 5 V supply, and boot sequence before retrying at 115200 baud.

## 2. Connect and calibrate the sensor node

Use the [KiCad pin map](../../hardware/kicad/README.md). Each sensor shares the board ground and 3.3 V supply.

| Peripheral | NodeMCU-32S signal pins | Check |
| --- | --- | --- |
| SH1106 OLED | GPIO22 clock, GPIO21 data | Address 0x3C or 0x3D |
| BH1750 | GPIO22 clock, GPIO21 data | Address 0x23 by default |
| MKE-S13 soil probe | GPIO34 analog input | Leave digital output disconnected |
| MKE-S12 rain probe | GPIO35 analog input | Leave digital output disconnected |

Use the actual probes to determine dry and wet endpoints. For the soil probe, record dry and wet soil readings. For the rain sensor, start with a dry plate, then distribute water evenly. Update SOIL_DRY_ADC, SOIL_WET_ADC, RAIN_DRY_ADC, and RAIN_WET_ADC in [the sensor sketch](../../firmware/nodemcu-sensors/AgriEye_NodeMCU_Sensors.ino) and rebuild. Default values are examples. Percentages depend on calibration.

The scheduler requests an OLED update every 500 ms. The light sensor and display have retry logic. A timing trace on the assembled board is still needed to measure the refresh period.

## 3. Check camera storage and capture

1. Back up the card before preparing a single FAT32 partition on a 32 GB microSD card. Power down before inserting or removing the card.
2. The one-bit SD_MMC bus uses GPIO14 for CLK, GPIO15 for CMD, and GPIO2 for D0. Check that JPEG files and their metadata are readable. A storage error should leave camera operation available.
3. In access point mode, connect to AgriEye-CAM using your configured password. Open http://192.168.4.1 for the camera page or http://192.168.4.1:81/stream for MJPEG. Station mode uses the network-assigned address.
4. Center one leaf in even light and request a classification. The camera captures VGA JPEG, takes a square crop, and resizes to 96 × 96. The page displays the predicted class, plant, and condition.
5. Review difficult captures before labeling them. Only a person should populate the human_label field. Keep images from the same session together in later evaluations.

See the [camera protocol](../../model-audit/camera_collection_protocol.md), [model history](MODEL_V8_V9_V10_VALIDATION.md), [research brief](CAMERA_AI_RESEARCH_BRIEF.md), and [source inventory](HEADER_INVENTORY.md). The shipped camera uses the retained model. The separate INT8 candidate failed the field evaluation.
