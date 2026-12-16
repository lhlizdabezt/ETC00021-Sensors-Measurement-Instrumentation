# AgriEye 3.4.0 verification record

August 20, 2026. Luong Hai Long. This English edition summarizes the original software checks. It does not report a new hardware run.

## Clean builds

Arduino CLI 1.5.1 and ESP32 core 3.3.11 built both targets with clean output directories and all warnings enabled. The remaining deprecation warning concerned std::is_pod in the bundled TensorFlow Lite Micro code.

| Target | Program storage used / available (bytes) | Static RAM used / available (bytes) | Board configuration |
| --- | ---: | ---: | --- |
| Camera 3.1.0 | 1,355,075 / 3,145,728 | 64,892 / 327,680 | esp32:esp32:esp32cam:FlashFreq=80,FlashMode=dio,PartitionScheme=huge_app |
| Sensor node 1.9.0 | 305,560 / 1,310,720 | 24,684 / 327,680 | esp32:esp32:nodemcu-32s |

Compared with 3.3.0, camera flash use fell by 5,156 bytes and static RAM use by 136 bytes. Node flash use fell by 568 bytes and static RAM use by 88 bytes.

## Software checks

Seven of seven unit tests passed. They covered allowed dependencies, driver interfaces, model identity, and the removal of UART telemetry and the web sensor API. Separate C++ modules handle the SH1106, BH1750, MKE-S12, and MKE-S13. The sketch schedules work. The camera logger uses the ESP32 file system and SD_MMC interfaces.

Playwright tested the embedded page with mocked camera responses at 390 × 1,200 pixels. The content and viewport widths both measured 390 pixels. The inference button displayed the example apple black rot result. The only requests were for the home page, stream, and inference endpoint. The test reported no console warnings or errors. It also checked heading structure, skip navigation, visible focus, alternative text, status announcements, and reduced motion.

The V10.1 notebook had a separate structural review. No model training or physical camera benchmark ran as part of these checks.

## Original package identifiers

The flash utility checks the manifest, lengths, and SHA-256 values before programming.

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| Camera model | 154,864 | 9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609 |
| Camera binary | 4,194,304 | f123a24b15195d20d31c72c9e2d1d1cd74f5c76c591104c056f84a7cf7cdb64e |
| Node binary | 4,194,304 | 52758b6886ae2e3d79d6f8f6e392fe68bb3fbf86be1a3c1e481a000673df15d2 |

## Physical tests still needed

Verify boot and serial communication on the target boards. Time the OLED updates and test BH1750 recovery. Over 30 minutes, measure MJPEG frame rate, median and 95th-percentile inference latency, and minimum free heap and PSRAM. Check the FAT32 card, JPEG and CSV outputs, and quota behavior. Calibrate each analog sensor with its own dry and wet references.
