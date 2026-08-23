#import "config.typ": gray-2, ink

#set document(title: "Bảng phân công công việc AgriEye")
#set page(
  width: 297mm,
  height: 210mm,
  margin: (top: 1.8cm, bottom: 1.8cm, left: 2cm, right: 2cm),
  numbering: none,
  footer: none,
)
#set text(font: "Times New Roman", size: 13pt, lang: "vi")
#set par(justify: false, leading: 0.50em, first-line-indent: 0pt)

#align(center)[#text(size: 17pt, weight: "bold")[BẢNG PHÂN CÔNG CÔNG VIỆC]]
#v(0.35cm)

#block(
  width: 100%,
  fill: gray-2,
  inset: (x: 10pt, y: 7pt),
  radius: 2pt,
)[
  #grid(
    columns: (7.1cm, 5.2cm, 3.2cm, 1fr),
    column-gutter: 8pt,
    row-gutter: 5pt,
    align: (right, left, right, left),
    [#strong[Giảng viên phụ trách môn học:]],
    [ThS. Lê Trung Khanh],
    [#strong[Lớp học:]],
    [24DTV_DKD3],

    [#strong[Tên môn học:]],
    [Cảm biến, đo, máy đo],
    [#strong[Nhóm đồ án:]],
    [AgriEye],
  )
]
#v(0.4cm)

#table(
  columns: (1.25cm, 4.0cm, 3.2cm, 14.0cm, 3.0cm),
  stroke: 0.60pt + ink,
  inset: (x: 9pt, y: 8pt),
  fill: (_, y) => if y == 0 { gray-2 },
  align: (center, center, center, center, center),
  table.header(
    [#text(weight: "bold")[Số#linebreak()thứ tự]],
    [#text(weight: "bold")[Họ và tên]],
    [#text(weight: "bold")[Mã số sinh viên]],
    [#text(weight: "bold")[Mô tả công việc]],
    [#text(weight: "bold")[Đóng góp]],
  ),
  [1],
  [#strong[Lương Hải Long]],
  [22207056],
  [Xây dựng bộ dữ liệu ảnh và notebook trên Kaggle; huấn luyện, đánh giá mô hình bằng TensorFlow và xuất mô hình TensorFlow Lite INT8; tích hợp mô hình vào ESP32-CAM; lập trình Wi-Fi, máy chủ web nội bộ và lưu ảnh trên microSD; chuẩn bị cây cà chua cho buổi chạy thử; trình bày phần thị giác máy tính trong báo cáo.],
  [#strong[33,(33)%]],

  [2],
  [#strong[Nguyễn Tuấn Kiệt]],
  [24207024],
  [Viết thư viện riêng cho cảm biến mưa MKE-S12; thiết kế sơ đồ nguyên lý node cảm biến bằng Altium Designer; trình bày phần cảm biến mưa và sơ đồ nguyên lý trong báo cáo.],
  [#strong[33,(33)%]],

  [3],
  [#strong[Trần Tấn Đạt]],
  [24207008],
  [Chuẩn bị và kiểm kê linh kiện, dây bus, NodeMCU-32S và đế ra chân; viết thư viện riêng cho cảm biến độ ẩm đất MKE-S13; lắp node cảm biến và hoàn thiện phần hiển thị trên OLED; ghi lại danh mục linh kiện, phương pháp đọc ADC và quy trình kiểm tra MKE-S13 trong báo cáo.],
  [#strong[33,(33)%]],
)
