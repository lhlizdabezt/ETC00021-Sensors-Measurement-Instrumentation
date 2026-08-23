# Ghi chú phát hành AgriEye 3.4.0

## Thay đổi kiến trúc

- ESP32-CAM chỉ còn camera OV2640, TinyML, trang kết quả AI và SD logger.
- Xóa toàn bộ UART telemetry, `/api/sensors`, JavaScript polling và giao diện cảm biến khỏi camera.
- NodeMCU-32S đọc ba cảm biến và hiển thị cục bộ trên OLED mỗi 500 ms.
- BH1750, MKE-S12, MKE-S13 và SH1106 tiếp tục dùng driver `.h/.cpp` riêng do dự án viết.
- GPIO17 của NodeMCU và GPIO13 của ESP32-CAM không còn dùng cho đường UART giữa hai bo.

## Lý do

Polling HTTP và parser UART không còn tạo giá trị sau khi quyết định chỉ hiển thị cảm biến trên OLED. Xóa cả đường dữ liệu giúp giảm source, flash/RAM tĩnh và số công việc tuần hoàn trên ESP32-CAM; luồng MJPEG vẫn chạy ở cổng 81 trên task riêng.

## Giới hạn bằng chứng

Release phải qua clean build, unit test, kiểm chính sách source và kiểm giao diện bằng trình duyệt. FPS và độ trễ thực tế vẫn cần đo trên đúng bo ESP32-CAM, nguồn cấp và mạng sử dụng khi trình diễn.
