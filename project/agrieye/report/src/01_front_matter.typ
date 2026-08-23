#import "../config.typ": *

#let acknowledgements-page() = [
  #unnumbered-chapter([LỜI CẢM ƠN])
  Nhóm trân trọng cảm ơn ThS. Lê Trung Khanh đã định hướng yêu cầu của học phần Cảm biến, đo, máy đo, đặc biệt về phân rã công việc, thư viện cảm biến riêng và bằng chứng kỹ thuật. Nhóm cảm ơn Khoa Điện tử – Viễn thông, Trường Đại học Khoa học Tự nhiên, ĐHQG-HCM đã tạo điều kiện học tập và thực hành.
  #v(1fr) #align(right)[Thành phố Hồ Chí Minh, tháng 08 năm 2026] #align(
    right,
  )[#strong[Nhóm AgriEye]] #pagebreak()
]

#let commitment-page() = [
  #unnumbered-chapter([CAM KẾT])
  Nhóm cam kết số liệu, hình ảnh và kết quả được trình bày trong báo cáo có nguồn gốc rõ ràng. Các kết quả chỉ được kết luận trong phạm vi bằng chứng hiện có; những chỉ tiêu chưa đo trực tiếp trên bo mạch được ghi là kế hoạch kiểm chứng, không được suy diễn thành kết quả thực nghiệm. Tài liệu tham khảo được trích dẫn theo IEEE. @faculty2023
  #v(1.2cm) #align(center)[#grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 1cm,
    align(center)[#strong[LƯƠNG HẢI LONG]#linebreak()MSSV: 22207056],
    align(center)[#strong[NGUYỄN TUẤN KIỆT]#linebreak()MSSV: 24207024],
    align(center)[#strong[TRẦN TẤN ĐẠT]#linebreak()MSSV: 24207008],
  )]
  #pagebreak()
]

#let abstract-vi-page() = [
  #unnumbered-chapter([TÓM TẮT])
  AgriEye là nguyên mẫu AIoT quan sát cây trồng tại biên, được xây dựng cho học phần Cảm biến, đo, máy đo. Hệ thống tách thành NodeMCU-32S cho chuỗi đo và ESP32-CAM cho chuỗi ảnh. Ở node đo, MKE-S13, MKE-S12 và BH1750 lần lượt cung cấp tín hiệu độ ẩm đất, chỉ số ướt do mưa và độ rọi. Hai kênh analog đều được lấy nhiều mẫu nhưng dùng bộ lọc riêng: MKE-S13 tính trung bình cộng, còn MKE-S12 loại một mẫu cực tiểu và một mẫu cực đại; sau đó mỗi đầu dò được quy đổi theo hai mốc hiệu chuẩn của chính nó. BH1750 được đọc trực tiếp qua I²C. Các giá trị kết quả được hiển thị cục bộ trên OLED SH1106 theo lịch 500 ms, còn từng driver được tổ chức bằng giao diện `.h` và hiện thực `.cpp` để tách giao tiếp phần cứng khỏi sketch điều phối.

  Ở node ảnh, ESP32-CAM thu JPEG từ OV2640, crop vùng lá, resize về tensor $96 times 96 times 3$ và chạy phân loại INT8 bằng TensorFlow Lite for Microcontrollers. Thẻ microSD FAT32 giữ JPEG và metadata của mẫu khó; nhãn dự đoán không được xem là nhãn thật và chỉ được dùng lại sau khi có xác nhận của người kiểm tra. Báo cáo trình bày chuỗi đo, kiến trúc firmware, xử lý ảnh, lượng tử hóa, dữ liệu huấn luyện, bằng chứng xuất model và giao thức nghiệm thu. Artifact huấn luyện được báo cáo đúng trạng thái `REVIEW_REQUIRED`: kết quả tốt trên miền ảnh sạch không thay thế cho đánh giá ảnh hiện trường hoặc cho một kết luận chẩn đoán bệnh. Các chỉ tiêu chưa được đo có kiểm soát trên bo mạch, gồm accuracy hiện trường, độ trễ và độ lặp lại cảm biến, được ghi là giới hạn và kế hoạch kiểm chứng, không được suy diễn thành kết quả thực nghiệm.
  #v(
    0.18cm,
  ) #noindent[*Từ khóa:* AIoT, ESP32-CAM, BH1750, cảm biến mưa, cảm biến độ ẩm đất, TinyML.] #pagebreak()
]

#let abstract-en-page() = [
  #unnumbered-chapter([ABSTRACT])
  AgriEye is an edge AIoT prototype for plant observation in the Sensor, Measurement and Instrumentation course. A NodeMCU-32S forms the measurement node: MKE-S13, MKE-S12 and BH1750 acquire soil-moisture indication, rain-surface wetness and illuminance. Both analog channels are sampled repeatedly, but their filters differ: MKE-S13 uses the arithmetic mean, whereas MKE-S12 removes one minimum and one maximum sample. Each probe is then mapped against its own two calibration references; BH1750 is read directly over I²C. Measurements are displayed on an SH1106 OLED at a 500 ms schedule. Each hardware driver is separated into a header and a source implementation, leaving the sketch responsible only for scheduling and coordination.

  The ESP32-CAM image node captures OV2640 JPEG frames, crops the leaf region, resizes it to a $96 times 96 times 3$ tensor and invokes an INT8 classifier through TensorFlow Lite for Microcontrollers. A FAT32 microSD card preserves difficult JPEG samples and their metadata for human-confirmed relabelling; an inference label is never treated as ground truth. This report documents the measurement chain, firmware architecture, image processing, quantisation, training artefacts and the hardware acceptance protocol. The exported training artefact is explicitly reported as `REVIEW_REQUIRED`: strong performance on clean images does not establish field performance or a plant-disease diagnosis claim. Field accuracy, inference latency and sensor repeatability remain planned controlled measurements rather than reported results.
  #v(
    0.18cm,
  ) #noindent[*Keywords:* AIoT, ESP32-CAM, illuminance, rain sensing, TinyML, edge vision.] #pagebreak()
]

#let abbreviations-page() = [
  #unnumbered-chapter([DANH SÁCH CHỮ VIẾT TẮT])
  #tbl(
    standard-table(
      columns: (2.3cm, 4.4cm, 1fr),
      cell-head([Ký hiệu]),
      cell-head([Tên tiếng Anh]),
      cell-head([Diễn giải]),
      cell([ADC]),
      cell([Analog-to-Digital Converter]),
      cell([Bộ chuyển đổi tương tự – số]),
      cell([AI]),
      cell([Artificial Intelligence]),
      cell([Trí tuệ nhân tạo]),
      cell([I²C]),
      cell([Inter-Integrated Circuit]),
      cell([Bus nối tiếp hai dây]),
      cell([INT8]),
      cell([Signed 8-bit integer]),
      cell([Lượng tử hóa 8 bit có dấu]),
      cell([MCU]),
      cell([Microcontroller Unit]),
      cell([Vi điều khiển]),
      cell([OLED]),
      cell([Organic Light-Emitting Diode]),
      cell([Màn hình hiển thị]),
      cell([TFLM]),
      cell([TensorFlow Lite for Microcontrollers]),
      cell([Runtime suy luận cho MCU]),
    ),
    [Danh sách chữ viết tắt],
  )
  #pagebreak()
]
