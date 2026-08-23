#set page(
  paper: "a4",
  flipped: true,
  margin: (x: 14mm, y: 12mm),
)
#set text(font: "Times New Roman", size: 11.5pt, lang: "vi")
#set par(leading: 0.58em)
#set table(
  inset: (x: 7pt, y: 5.5pt),
  stroke: 0.65pt + rgb("6B7280"),
)

#let title-cell(body, columns) = table.cell(
  colspan: columns,
  align: center + horizon,
  fill: rgb("17365D"),
  inset: (x: 8pt, y: 7pt),
)[#text(fill: white, weight: "bold", size: 14pt)[#body]]

#let header-cell(body) = table.cell(
  align: center + horizon,
  fill: rgb("D9EAF7"),
  inset: (x: 7pt, y: 6pt),
)[#text(weight: "bold")[#body]]

#table(
  columns: (0.45fr, 0.95fr, 2.35fr, 0.45fr, 3.1fr),
  align: (
    center + horizon,
    center + horizon,
    left + horizon,
    center + horizon,
    left + horizon,
  ),
  fill: (_, y) => if y > 1 and calc.even(y) { rgb("F6F8FA") },
  title-cell([DANH SÁCH LINH KIỆN], 5),
  table.header(
    header-cell([STT]),
    header-cell([Ký hiệu]),
    header-cell([Linh kiện / mô-đun]),
    header-cell([SL]),
    header-cell([Ghi chú nhận dạng]),
  ),
  [1],
  [A1],
  [NodeMCU-32S (ESP32 Development Board, 38 chân)],
  [1],
  [Bộ xử lý trung tâm; gắn trên đế ra chân.],

  [2],
  [A2],
  [Đế ra chân NodeMCU-32S / ESP32 38 chân],
  [1],
  [Socket/terminal nối 1:1; không đổi tên chân.],

  [3],
  [DISP1],
  [OLED 1,3 inch SH1106, giao tiếp I2C],
  [1],
  [Header 4 chân: GND, VCC, SCL/SCK, SDA.],

  [4],
  [U1],
  [Cảm biến ánh sáng BH1750, giao tiếp I2C],
  [1],
  [Header 4 chân: GND, VCC, SCL, SDA; địa chỉ 0x23.],

  [5],
  [J1],
  [Cảm biến độ ẩm đất MKE-S13],
  [1],
  [Dùng ngõ ra tương tự AO; không dùng DO.],

  [6],
  [J2],
  [Cảm biến mưa MKE-S12],
  [1],
  [Dùng ngõ ra tương tự AO; không dùng DO.],
)

#v(11pt)

#table(
  columns: (0.42fr, 1.35fr, 4.65fr, 2.15fr),
  align: (center + horizon, center + horizon, left + horizon, left + horizon),
  fill: (_, y) => if y > 1 and calc.even(y) { rgb("F6F8FA") },
  title-cell([DANH SÁCH NỐI CHÂN GIỮA CÁC LINH KIỆN], 4),
  table.header(
    header-cell([STT]),
    header-cell([Linh kiện]),
    header-cell([Chân linh kiện → chân NodeMCU-32S]),
    header-cell([Ghi chú]),
  ),
  [1],
  [OLED SH1106],
  [VCC → 3V3; GND → GND; SDA → GPIO21; SCL/SCK → GPIO22.],
  [I2C; firmware dò địa chỉ 0x3C, sau đó 0x3D.],

  [2],
  [BH1750],
  [VCC → 3V3; GND → GND; SDA → GPIO21; SCL → GPIO22.],
  [I2C địa chỉ 0x23; dùng chung bus với OLED.],

  [3],
  [MKE-S13],
  [VCC → 3V3; GND → GND; AO → GPIO34; DO → không nối (NC).],
  [GPIO34 thuộc ADC1 và chỉ dùng làm ngõ vào.],

  [4],
  [MKE-S12],
  [VCC → 3V3; GND → GND; AO → GPIO35; DO → không nối (NC).],
  [GPIO35 thuộc ADC1 và chỉ dùng làm ngõ vào.],
)
