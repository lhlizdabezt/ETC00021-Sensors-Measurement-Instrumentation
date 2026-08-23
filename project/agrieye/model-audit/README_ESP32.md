# Tích hợp model AgriEye CAM38 vào ESP32-CAM

- Status: `REVIEW_REQUIRED`
- Deployment approved: `False`
- Nếu giá trị trên là `False`, dừng tại đây và không thay model firmware.

1. Thay model/header/config bằng ba file `agri_eye_cam38_*` từ gói này.
2. Bật PSRAM và dùng partition đủ chỗ.
3. Chụp JPEG VGA, decode RGB888, center-crop 480x480 và resize bilinear 96x96.
4. Quantize từng kênh RGB theo `agri_eye_cam38_config.h`.
5. Sau `Invoke()`, lấy top-1/top-2; trả UNKNOWN nếu confidence < 0.325 hoặc margin < 0.020.
6. Chỉ gọi suy luận theo nút `/api/infer`; không chạy liên tục cùng MJPEG.

Operator resolver:

```cpp
MicroMutableOpResolver<5> resolver;
resolver.AddConv2D();
resolver.AddDepthwiseConv2D();
resolver.AddFullyConnected();
resolver.AddMean();
resolver.AddSoftmax();
```
