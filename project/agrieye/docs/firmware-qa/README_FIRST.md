# AgriEye 3.4.0 — hướng dẫn lắp, nạp và vận hành

Đây là bản phát hành duy nhất cần dùng. Hệ thống tách trách nhiệm rõ ràng:

- ESP32-CAM `3.1.0-camera-ai-only`: camera VGA, AI 38 lớp, trang web camera/AI và ghi dữ liệu thực địa lên microSD.
- NodeMCU-32S `1.9.0-oled-only-custom-drivers`: đọc độ ẩm đất, mưa, ánh sáng và cập nhật OLED mỗi 500 ms.
- `AgriEye_Flasher_3.4.0.exe`: GUI Windows ngoại tuyến; không cần BAT, Python hoặc Arduino IDE khi nạp firmware đã biên dịch.

Website ESP32-CAM không còn số liệu cảm biến, `/api/sensors`, polling JavaScript hay UART telemetry. Các phép đo chỉ hiện trên OLED để giảm tải cho camera.

## 1. Nạp firmware bằng GUI

1. Giải nén toàn bộ ZIP vào một thư mục bình thường; không chạy EXE bên trong ZIP.
2. Mở `AgriEye_Flasher_3.4.0.exe` và chờ trạng thái `[ĐẠT] Gói firmware`.
3. Chỉ cắm một bo cần nạp. Chọn đúng thiết bị và đúng COM đang hiện trong Device Manager.
4. Bấm **Kiểm tra kết nối**. GUI chỉ cho phép nạp khi `chip-id` của cùng cặp thiết bị/COM vừa được xác minh.
5. Bấm **Nạp & xác minh**; không rút cáp cho đến khi hoàn tất.

ESP32-CAM không tự vào bootloader: nối IO0–GND, nhấn RESET, chạy kiểm tra/nạp; sau khi nạp xong tháo IO0–GND và nhấn RESET. NodeMCU-32S thường tự reset; nếu thất bại, giữ BOOT trong lúc nhấn-thả EN.

Nếu COM xuất hiện nhưng không boot: dùng cáp USB có dữ liệu, nguồn 5 V ổn định, chung GND, đóng Serial Monitor, thử 115200 baud và thực hiện lại đúng trình tự IO0/RESET. Không cấp ESP32-CAM từ chân 3,3 V yếu của USB-UART.

## 2. Lắp NodeMCU-32S trên đế ra chân

Ưu tiên cắm NodeMCU vào đế terminal/breakout, siết dây trực tiếp; chỉ dùng breadboard nếu đế không cung cấp đủ điểm chung 3,3 V/GND.

| Thiết bị | Chân module | NodeMCU-32S | Nguồn |
|---|---|---|---|
| OLED SH1106 1,30 inch | `GND VCC SCK SDA` | `GND 3V3 GPIO22 GPIO21` | 3,3 V |
| BH1750 | `GND VCC SCL SDA` | `GND 3V3 GPIO22 GPIO21` | 3,3 V |
| MKE-S13 đất | `GND VCC AO` | `GND 3V3 GPIO34` | 3,3 V |
| MKE-S12 mưa | `GND VCC AO` | `GND 3V3 GPIO35` | 3,3 V |

OLED và BH1750 dùng chung bus I²C. Firmware tự dò OLED `0x3C/0x3D`; BH1750 mặc định `0x23`. Chỉ dùng ngõ analog `AO` của MKE-S12/MKE-S13; để trống `DO`.

Không nối GPIO17 NodeMCU sang GPIO13 ESP32-CAM nữa. Hai bo không trao đổi cảm biến trong V3.4.0.

## 3. Thư viện tự viết và cấu trúc linh kiện

Mỗi ngoại vi có interface và implementation riêng:

- `AgriEyeOledSH1106.h/.cpp`: framebuffer và giao tiếp SH1106.
- `LightSensorBH1750.h/.cpp`: lệnh I²C, raw→lux, trạng thái và reconnect.
- `RainSensorMKE_S12.h/.cpp`: lấy mẫu ADC, lọc, hiệu chuẩn và phần trăm ướt.
- `SoilMoistureMKE_S13.h/.cpp`: lấy mẫu ADC, lọc, hiệu chuẩn và phần trăm ẩm đất.
- `AgriEyeSdLogger.h/.cpp`: mount, quota và ghi ảnh/metadata thực địa.

File `.ino` chỉ cấu hình, lập lịch và phối hợp module; không chứa thuật toán driver mưa hoặc giao dịch BH1750. Không dùng thư viện cài từ Arduino Library Manager.

Cần phân biệt chính xác: `Arduino.h`, `Wire.h`, `WiFi.h`, `WebServer.h`, `esp_camera.h`, `FS.h` và `SD_MMC.h` thuộc ESP32 board core. TensorFlow Lite Micro được vendor trong sketch và giữ giấy phép. Vì vậy release đạt yêu cầu “không cài thư viện từ Library Manager”, nhưng không được mô tả sai rằng toàn bộ nền tảng/runtime đều do nhóm tự viết.

## 4. Hiệu chuẩn cảm biến

Trong `AgriEye_NodeMCU_Sensors.ino`, đo lại trên đúng phần cứng:

- MKE-S13: đặt ngoài không khí/đất khô để lấy `SOIL_DRY_ADC`; đặt trong đất ướt để lấy `SOIL_WET_ADC`.
- MKE-S12: để mặt dò khô lấy `RAIN_DRY_ADC`; phủ nước đều lấy `RAIN_WET_ADC`.

Giá trị phần trăm chỉ có ý nghĩa sau hiệu chuẩn. Không dùng ADC mặc định làm số liệu thực nghiệm chính thức.

## 5. OLED và nhịp cập nhật

OLED hiển thị `DO AN CAM BIEN DO`, độ ẩm đất, mưa và ánh sáng. Scheduler dùng `DISPLAY_INTERVAL_MS = 500` và không chặn 500 ms bằng `delay(500)`. BH1750/OLED có cơ chế thử kết nối lại; lỗi một ngoại vi không dừng toàn node.

## 6. microSD 32 GB FAT32

1. Sao lưu dữ liệu rồi định dạng thẻ một phân vùng FAT32.
2. Tắt nguồn ESP32-CAM, gắn thẻ đúng chiều và cấp nguồn lại.
3. Firmware dùng SD_MMC 1-bit: GPIO14 CLK, GPIO15 CMD, GPIO2 D0. GPIO12 và GPIO13 không dùng cho SD ở chế độ này.
4. Logger lưu mẫu khó và metadata để phục vụ vòng lặp gán nhãn/fine-tune; `human_label` ban đầu để trống và phải được con người xác nhận.

Không cắm/rút thẻ khi bo đang hoạt động. Logger fail-open: lỗi thẻ không được phép làm dừng camera/AI.

## 7. Dùng camera và AI

Nếu chưa điền Wi-Fi, ESP32-CAM tạo AP `AgriEye-CAM`, mật khẩu `agrieye2026`:

- trang camera/AI: `http://192.168.4.1`;
- MJPEG: `http://192.168.4.1:81/stream`.

Trang chỉ hiển thị camera, label gốc, tên cây và bệnh/trạng thái. Đặt một lá chiếm phần lớn khung vuông, giữ camera cố định và dùng ánh sáng khuếch tán đều. Firmware chụp JPEG VGA 640×480, crop giữa, hạ mẫu bilinear về 96×96 và chỉ suy luận khi bấm nút.

Việc bỏ telemetry giúp giảm công việc tuần hoàn, nhưng không tự bảo đảm FPS trên mọi mạng/nguồn. Cần đo FPS MJPEG, p95 latency AI, heap/PSRAM và nhiệt độ trên bo thật trước khi báo cáo kết quả cuối.

## 8. Trạng thái model

Firmware giữ model có SHA-256 `9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609`. Ver8 không qua gate field/OOD; Ver9 và Ver10 thất bại trước khi tạo candidate hợp lệ. Không thay model chỉ vì notebook chạy xong; chỉ tích hợp candidate đạt toàn bộ gate đa miền, OOD, INT8 và held-out.

Notebook tham chiếu nằm tại `training/AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb`. Đọc `MODEL_V8_V9_V10_VALIDATION.md` và `CAMERA_AI_RESEARCH_BRIEF.md` trước khi train lại.

## 9. Hồ sơ QA

- `QA_REPORT.md`: bằng chứng build/test và giới hạn xác minh.
- `HEADER_INVENTORY.md`: kiểm kê source, driver và phụ thuộc.
- `THIRD_PARTY_NOTICES.md`: xuất xứ runtime/phụ thuộc.
- `SHA256SUMS.txt`: checksum toàn gói.

Lỗi BAT `The system cannot find the batch label specified - CHECK_PACKAGE` chỉ đến từ bản/shortcut cũ; V3.4.0 không chứa `.bat`, `.cmd` hoặc `.ps1`.
