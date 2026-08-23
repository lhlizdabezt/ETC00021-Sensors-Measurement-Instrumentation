# Biên bản QA kỹ thuật — AgriEye 3.4.0

**Ngày:** 2026-08-20  
**Sinh viên:** Lương Hải Long — **MSSV:** 22207056

## 1. Phạm vi và kết luận

| Thành phần | Kết quả | Giới hạn bằng chứng |
|---|---|---|
| ESP32-CAM `3.1.0-camera-ai-only` | PASS clean build | Chưa đo FPS/latency trên bo thật |
| NodeMCU `1.9.0-oled-only-custom-drivers` | PASS clean build | Chu kỳ 500 ms xác nhận từ source; chưa đo logic analyzer |
| Chính sách source | PASS 7/7 unit test | Kiểm tĩnh + hash, không thay thế kiểm phần cứng |
| Web camera/AI | PASS Playwright | API camera được mock từ cùng `INDEX_HTML` |
| Notebook V10.1 | Kiểm cấu trúc riêng | Không tuyên bố train lại trong phiên QA firmware này |
| Model tích hợp | Giữ model đã phê duyệt | Candidate Ver8/9/10 chưa đủ điều kiện thay thế |

## 2. Clean build

- Arduino CLI 1.5.1; ESP32 board core 3.3.11.
- Camera FQBN: `esp32:esp32:esp32cam:FlashFreq=80,FlashMode=dio,PartitionScheme=huge_app`.
- Node FQBN: `esp32:esp32:nodemcu-32s`.
- Cả hai dùng `--clean`, `--warnings all`, build path và output path ngoài release.

| Firmware | Program storage | Tỷ lệ | Global RAM | Tỷ lệ |
|---|---:|---:|---:|---:|
| Camera 3.1.0 | 1.355.075 byte | 43% / 3.145.728 | 64.892 byte | 19% / 327.680 |
| Node 1.9.0 | 305.560 byte | 23% / 1.310.720 | 24.684 byte | 7% / 327.680 |

So với V3.3.0, camera giảm 5.156 byte flash và 136 byte RAM tĩnh; Node giảm 568 byte flash và 88 byte RAM tĩnh. Cảnh báo compile còn lại đến từ `std::is_pod` deprecated trong TFLM vendored; build không có lỗi.

## 3. Debloat cảm biến khỏi ESP32-CAM

Đã xóa khỏi source và manifest:

- protocol, receiver và transmitter UART;
- `HardwareSerial` và dây GPIO17→GPIO13;
- endpoint `/api/sensors` và `handleSensors`;
- polling 500 ms, trạng thái UART và toàn bộ DOM/CSS cảm biến.

Regression test từ chối release nếu các token/file này xuất hiện trở lại. Camera vẫn giữ `/stream`, `/api/infer`, label, tên cây và bệnh/trạng thái.

## 4. Chính sách driver tự viết

- SH1106, BH1750, MKE-S12 và MKE-S13 đều có `.h/.cpp` riêng.
- `.ino` không chứa `analogRead(RAIN_PIN)`, thuật toán quy đổi mưa hoặc giao dịch BH1750.
- Node không include Wi-Fi, HTTP, DHT20 hoặc thư viện cảm biến từ Library Manager.
- SD logger là module dự án tự viết; camera/FS/SD_MMC thuộc ESP32 board core.
- TFLM và các `third_party` được vendor, không phải code tự viết; giấy phép được giữ trong gói.

## 5. QA giao diện

Playwright tải trực tiếp `INDEX_HTML` trích từ PROGMEM ở viewport 390×1200:

- không tràn ngang: `scrollWidth = clientWidth = 390`;
- semantic `h1/h2`, skip-link, ảnh có alt/kích thước, nút có focus-visible, trạng thái async có `aria-live`;
- bấm **Nhận dạng AI** cập nhật `Apple___Black_rot`, `Táo`, `Bệnh thối đen`;
- 0 console error, 0 warning;
- request chỉ gồm `/`, `/stream`, `/api/infer`; không có `/api/sensors`;
- DOM có 0 phần tử sensor/soil/light/rain.

Đối chiếu Web Interface Guidelines ngày kiểm thử: không có `transition: all`, không vô hiệu zoom, ảnh có kích thước, action dùng `<button>`, layout dùng CSS Grid và hỗ trợ reduced motion.

## 6. Bất biến firmware/package

- Model nhúng: 154.864 byte; SHA-256 `9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609`.
- Camera merged BIN: 4.194.304 byte; SHA-256 `f123a24b15195d20d31c72c9e2d1d1cd74f5c76c591104c056f84a7cf7cdb64e`.
- Node merged BIN: 4.194.304 byte; SHA-256 `52758b6886ae2e3d79d6f8f6e392fe68bb3fbf86be1a3c1e481a000673df15d2`.
- GUI khóa manifest, kích thước và SHA trước khi cho phép flash.

## 7. Việc bắt buộc xác nhận trên phần cứng

1. Boot/nạp đúng COM8 hoặc COM thực tế bằng nguồn 5 V ổn định.
2. Đo chu kỳ OLED bằng timestamp/logic analyzer và kiểm BH1750 reconnect.
3. Đo FPS MJPEG, p50/p95 latency AI, heap/PSRAM thấp nhất trong 30 phút.
4. Mount microSD FAT32 32 GB, kiểm CSV/JPEG và quota tối thiểu.
5. Hiệu chuẩn riêng MKE-S12/MKE-S13 trên đúng mẫu cảm biến.

Không dùng kết quả browser mock hoặc clean build để tuyên bố đã kiểm phần cứng thật.
