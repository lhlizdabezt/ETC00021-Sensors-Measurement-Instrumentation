#import "../config.typ": *

= GIỚI THIỆU ĐỀ TÀI

== Bối cảnh và động cơ

Canh tác cần theo dõi đồng thời trạng thái lá và điều kiện môi trường. Tuy nhiên, ảnh lá do camera rẻ tiền thu được chịu ảnh hưởng mạnh của tiêu cự, rung, nền và ánh sáng; vì vậy kết quả phân loại chỉ nên được dùng như một tín hiệu sàng lọc, không thay thế kết luận nông học. Bộ dữ liệu PlantVillage là một nền tảng quan trọng cho nhận diện bệnh lá, nhưng khác biệt giữa ảnh có kiểm soát và ảnh hiện trường phải được xem là rủi ro miền dữ liệu. @hughes2015 @mohanty2016

#fig(
  framed-image("assets/RiceSheathArk_USDA_PD.jpg", height: 10.6cm),
  [Ví dụ triệu chứng bệnh trên lá lúa. Ảnh phạm vi công cộng của USDA Agricultural Research Service qua Wikimedia Commons. @wikimediaRice],
)

Khác biệt về triệu chứng và điều kiện chụp làm cho một ảnh đơn lẻ không đủ để xác định chắc chắn bệnh. Mục tiêu của nhận diện tại biên là ưu tiên ghi nhận một mẫu đáng chú ý và cung cấp nhãn sàng lọc có điều kiện, sau đó mở đường cho xác nhận của con người. Vì vậy, báo cáo chỉ giữ một ảnh bệnh lá làm bối cảnh; các ảnh lắp ráp và ảnh kết quả về sau đều phải đóng vai trò bằng chứng kỹ thuật riêng, không lặp lại chức năng minh họa.

Hồ sơ VEDC của nhóm định hướng AgriEye như một hệ thống AI nhúng cho IoT thông minh trong nông nghiệp: quan sát bệnh qua camera kết hợp các đại lượng độ ẩm đất, ánh sáng và mưa. @vedc2026 Báo cáo này điều chỉnh định hướng đó theo hiện trạng kỹ thuật: suy luận được thực hiện tại ESP32-CAM; dữ liệu cảm biến không truyền sang trang web camera để tránh cạnh tranh tài nguyên với stream và inference.

== Mục tiêu và tiêu chí kỹ thuật

#tbl(
  standard-table(
    columns: (1.45cm, 4.05cm, 1fr),
    cell-head([Mã]),
    cell-head([Mục tiêu]),
    cell-head([Tiêu chí kiểm chứng]),
    cell([G1]),
    cell([Đo môi trường tại node riêng]),
    cell(
      [Driver I²C/analog tách header và hiện thực; OLED cập nhật theo scheduler 500 ms],
    ),
    cell([G2]),
    cell([Nhận diện ảnh tại biên]),
    cell(
      [Camera JPEG VGA, crop–resize $96 times 96 times 3$, model INT8 và nhãn tiếng Việt],
    ),
    cell([G3]),
    cell([Thu thập mẫu khó có trách nhiệm]),
    cell(
      [microSD FAT32 ghi ảnh và metadata; nhãn ban đầu không tự xem là ground truth],
    ),
    cell([G4]),
    cell([Báo cáo có thể nghiệm thu]),
    cell(
      [Build, giao diện và mọi chỉ tiêu chưa đo được phân loại đúng phạm vi],
    ),
  ),
  [Mục tiêu kỹ thuật và tiêu chí đánh giá],
)

== Phạm vi và giới hạn

#callout(
  [Phạm vi bằng chứng],
  [Bản hiện hành có bằng chứng build sạch, cấu trúc firmware, ảnh lắp ráp và ảnh giao diện. FPS MJPEG, $p_(50)$/$p_(95)$ inference, độ chính xác sensor, độ chính xác mô hình trên hiện trường và độ bền microSD phải được đo bằng protocol nghiệm thu trước khi báo cáo như kết quả phần cứng. @release340],
  kind: "scope",
)

Phần tổng quan chỉ giữ các kiến thức trực tiếp phục vụ thiết kế: chuỗi đo, giao tiếp I²C/ADC, xử lý ảnh tại MCU và kiểm chứng. Cách giới hạn này phù hợp hướng dẫn của khoa, theo đó lý thuyết không liên quan trực tiếp đến phần thực hiện chính phải được trình bày ngắn gọn. @faculty2023

Đề tài được tổ chức quanh ba câu hỏi kỹ thuật: cảm biến có được quy đổi và hiệu chuẩn đúng đơn vị hay không; ảnh đầu vào có đạt điều kiện để suy luận hay không; và nhãn trả về có đủ bằng chứng để chấp nhận hay chỉ nên đưa vào hàng chờ kiểm tra. Ba câu hỏi này xác định các điểm đo, các ngưỡng chất lượng ảnh và protocol đánh giá sau cùng. Hồ sơ VEDC 2026 được dùng để truy vết nguồn gốc ý tưởng, nhưng poster không được lặp lại trong chương chính vì không bổ sung bằng chứng thiết kế cho học phần. @vedc2026
