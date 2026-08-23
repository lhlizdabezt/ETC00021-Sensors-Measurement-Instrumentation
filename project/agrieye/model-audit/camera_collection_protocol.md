# Giao thức thu ảnh AgriEye ESP32-CAM

1. Dùng đúng ESP32-CAM AI-Thinker + OV2640 sẽ trình diễn.
2. Cấp nguồn 5 V ổn định; lau ống kính và chỉnh focus thủ công tại khoảng cách làm việc cuối.
3. Dùng ánh sáng tán đều, tránh phản xạ gắt; vẫn thu một phần ảnh tối, bóng đổ và ngược sáng để kiểm định.
4. Chụp JPEG VGA 640x480, để lá chiếm khoảng 60-85% khung hình; firmware center-crop 480x480 rồi resize 96x96.
5. Mỗi lớp nên có ít nhất 200-500 ảnh từ nhiều lá/cây/ngày chụp. Không chia các frame liên tiếp của cùng một lá sang cả train và validation.
6. Thu riêng `unknown/`: bàn tay, đất, chậu, nền không lá, lá quá mờ và bệnh ngoài taxonomy.
7. Sau khi train, kiểm tra cùng một ảnh ở Python và ESP32: tensor, top-1/top-2, confidence, margin và quyết định UNKNOWN.

Ngưỡng xuất từ lần chạy này: confidence=0.325, margin=0.020, mode=diagnostic_fallback. Nếu mode là `diagnostic_fallback`, ngưỡng chỉ phục vụ phân tích và không được nạp firmware.
