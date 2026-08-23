#import "../config.typ": *

= KIẾN TRÚC HỆ THỐNG VÀ PHẦN CỨNG

== Phân rã hai node

Kiến trúc tách hai nhiệm vụ theo tài nguyên. NodeMCU-32S chịu trách nhiệm cảm biến và OLED; ESP32-CAM chịu trách nhiệm camera, web camera/AI và microSD. Hai node không trao đổi telemetry thời gian thực trong thiết kế hiện hành. Việc tách này giảm tải cho ESP32-CAM, nơi JPEG, Wi-Fi và tensor arena cùng sử dụng bộ nhớ hạn chế. ESP32 tích hợp Wi-Fi, ADC, I²C và SD/MMC, thích hợp để tổ chức hai vai trò nói trên. @espressif2025

#measurement-diagram()

== Giao tiếp, chân kết nối và nguồn

#tbl(
  standard-table(
    columns: (2.75cm, 2.2cm, 3.55cm, 1fr),
    cell-head([Phần tử]),
    cell-head([Giao tiếp]),
    cell-head([Kết nối chính]),
    cell-head([Ghi chú thiết kế]),
    cell([OLED SH1106]),
    cell([I²C]),
    cell([SDA GPIO21; SCL GPIO22]),
    cell([3,3 V; dò 0x3C/0x3D]),
    cell([BH1750]),
    cell([I²C]),
    cell([SDA GPIO21; SCL GPIO22]),
    cell([Raw hai byte, đổi sang lux]),
    cell([MKE-S13]),
    cell([ADC]),
    cell([AO GPIO34]),
    cell([Hiệu chuẩn khô–ướt theo đầu dò]),
    cell([MKE-S12]),
    cell([ADC]),
    cell([AO GPIO35]),
    cell([Chỉ số ướt phụ thuộc hiệu chuẩn]),
    cell([ESP32-CAM + microSD]),
    cell([SD_MMC 1-bit]),
    cell([GPIO14, GPIO15, GPIO2]),
    cell([FAT32; lỗi thẻ không chặn camera/AI]),
  ),
  [Kết nối chức năng của hệ thống],
)

#fig(
  framed-image("assets/NguyenTuanKiet_Altium_NodeSensor.png", height: 14.2cm),
  [Sơ đồ nguyên lý node cảm biến do Nguyễn Tuấn Kiệt thiết kế bằng Altium Designer. Hình thể hiện NodeMCU-32S, OLED SH1106, BH1750, MKE-S12 và MKE-S13; bảng nối chân trong mục này được dùng để đối chiếu trước khi lắp mạch. Nguồn: Nguyễn Tuấn Kiệt, bản xuất Altium của nhóm.],
)

Nguồn 5 V cho ESP32-CAM cần đủ dòng khi camera và Wi-Fi cùng hoạt động. GPIO0 chỉ nối GND lúc vào bootloader khi nạp; sau đó tháo cầu nối và reset để chạy firmware. Các điều kiện này được ghi trong checklist nạp và khởi động; batch script không thay thế bước kiểm tra phần cứng. Sơ đồ nguyên lý Altium ở trên và log nạp firmware trong chương kiểm chứng là hai bằng chứng trực tiếp; ảnh mô-đun tham chiếu từ Internet được loại khỏi bản rút gọn vì không chứng minh cấu hình lắp ráp của nhóm.

== Phân lớp firmware

Mỗi linh kiện có interface `.h` và hiện thực `.cpp`; sketch chỉ khởi tạo, lập lịch và phối hợp trạng thái. Driver I²C xử lý OLED/BH1750; hai driver analog xử lý riêng MKE-S12 và MKE-S13. Cách tổ chức này tránh sao chép giao dịch bus rải rác trong `.ino`, đồng thời cho phép kiểm thử độc lập từng giao diện.

#tbl(
  standard-table(
    columns: (3.65cm, 5.1cm, 1fr),
    cell-head([Mô-đun]),
    cell-head([Chức năng]),
    cell-head([Giới hạn]),
    cell([AgriEyeOled#linebreak()SH1106]),
    cell([Framebuffer, flush I²C, hiển thị cục bộ]),
    cell([Không liên quan web camera]),
    cell([LightSensor#linebreak()BH1750]),
    cell([Lệnh I²C, raw→lux, retry]),
    cell([Không suy diễn PAR]),
    cell([RainSensor#linebreak()MKE_S12]),
    cell([Lấy mẫu ADC, trimmed mean, hiệu chuẩn]),
    cell([% ướt phụ thuộc mốc đầu dò]),
    cell([SoilMoisture#linebreak()MKE_S13]),
    cell([ADC, điện áp và % ẩm]),
    cell([Cần hiệu chuẩn theo đất]),
    cell([AgriEye#linebreak()SdLogger]),
    cell([Mount, quota, JPEG/metadata]),
    cell([Fail-open khi không có thẻ]),
  ),
  [Biên trách nhiệm của các thư viện do nhóm tổ chức],
)

== Bằng chứng lắp ráp

Sau khi lắp ráp, nhóm đối chiếu dây nối với sơ đồ nguyên lý theo ba nhóm tín hiệu: nguồn #box[3,3 V] và GND; bus I²C với SDA tại GPIO21 và SCL tại GPIO22; hai ngõ analog độc lập tại GPIO34 và GPIO35. Bước đối chiếu này chỉ xác nhận sự phù hợp giữa tài liệu nối chân và mạch lắp; nó không thay thế phép đo điện áp hoặc kiểm tra tín hiệu bằng máy hiện sóng hay máy phân tích logic.

#fig(
  framed-image("assets/field_20260820_093414.jpg", height: 10.2cm),
  [NodeMCU-32S, OLED SH1106 và cụm cảm biến trong lần kiểm tra nguyên mẫu. Hình được giữ làm bằng chứng lắp ráp duy nhất; các ảnh cùng góc nhìn đã được loại để tránh lặp nội dung. Nguồn: ảnh do nhóm chụp ngày 20/08/2026.],
)
