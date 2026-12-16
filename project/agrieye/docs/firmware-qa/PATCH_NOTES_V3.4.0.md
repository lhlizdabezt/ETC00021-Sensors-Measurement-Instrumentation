# AgriEye 3.4.0 architecture changes

The camera and sensor board work independently. The ESP32-CAM handles OV2640 capture, inference, the camera web page, and microSD logging. The NodeMCU-32S reads light, rain, and soil sensors and schedules an OLED update every 500 ms.

The boards no longer exchange sensor data over UART. The change removes the GPIO17-to-GPIO13 connection, the sensor API, browser polling, and sensor widgets from the camera. The camera still streams MJPEG on port 81 in a separate task.

The [build record](QA_REPORT.md) documents smaller binaries. Frame rate and inference latency still depend on physical measurements.
