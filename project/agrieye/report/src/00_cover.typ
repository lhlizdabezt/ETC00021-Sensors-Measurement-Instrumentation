#import "../config.typ": *

#let identity() = align(center)[
  #set par(first-line-indent: 0pt, justify: false, leading: 0.34em)
  #text(size: 12.8pt, weight: "bold")[ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH]
  #linebreak()
  #text(size: 12.8pt, weight: "bold")[TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN]
  #v(0.08cm)
  #text(size: 12.2pt, weight: "bold")[KHOA ĐIỆN TỬ – VIỄN THÔNG]
  #linebreak()
  #text(size: 11.6pt)[BỘ MÔN ĐIỆN TỬ]
]

#let course-band() = align(center)[
  #block(
    width: 12.8cm,
    inset: (x: 12pt, y: 8pt),
    fill: blue-soft,
    stroke: 0.75pt + blue,
    radius: 1.5pt,
  )[
    #set par(first-line-indent: 0pt, justify: false, leading: 0.28em)
    #align(center)[#text(
      size: 10.4pt,
      weight: "bold",
      fill: blue,
    )[24DTV_DKD3 #sym.space • #sym.space CẢM BIẾN, ĐO, MÁY ĐO]]
  ]
]

#let people() = [
  #set par(first-line-indent: 0pt, justify: false, leading: 0.34em)
  #grid(
    columns: (4.4cm, 0.28cm, 1fr),
    row-gutter: 4pt,
    [#strong[Giảng viên phụ trách]], [:], [ThS. LÊ TRUNG KHANH],
    [#strong[Sinh viên thực hiện]], [:], [22207056 — LƯƠNG HẢI LONG],
    [], [], [24207024 — NGUYỄN TUẤN KIỆT],
    [], [], [24207008 — TRẦN TẤN ĐẠT],
  )
]

#let title-block() = align(center)[
  #set par(first-line-indent: 0pt, justify: false, leading: 0.27em)
  #text(size: 13.2pt, weight: "bold")[BÁO CÁO ĐỒ ÁN CUỐI KỲ]
  #v(0.24cm)
  #text(
    size: 13.6pt,
    weight: "bold",
    fill: blue,
  )[AGRIEYE — AI NHÚNG CHO HỆ THỐNG IOT]
  #v(0.32cm)
  #title-rule(width: 11.2cm, thickness: 0.75pt)
  #v(0.28cm)
  #text(size: 17.2pt, weight: "bold")[HỆ THỐNG GIÁM SÁT MÔI TRƯỜNG]
  #linebreak()
  #text(size: 17.2pt, weight: "bold")[VÀ NHẬN DIỆN BỆNH LÁ CÂY TẠI BIÊN]
  #v(0.24cm)
  #text(
    size: 10.8pt,
    style: "italic",
    fill: gray-4,
  )[AgriEye: Edge Environmental Monitoring and Plant-Leaf Disease Recognition]
  #v(0.28cm)
  #title-rule(width: 11.2cm, thickness: 0.75pt)
]

#let outer-cover() = [
  #set page(numbering: none, footer: none)
  #rect(width: 100%, height: 100%, stroke: 2.4pt + ink, inset: 7pt)[
    #rect(width: 100%, height: 100%, stroke: 0.75pt + ink, inset: 15pt)[
      #identity() #v(0.36cm) #title-rule(width: 5cm) #v(0.45cm)
      #course-band() #v(0.60cm) #title-block() #v(0.58cm) #people()
      #v(1fr) #align(center)[#text(
          size: 11.5pt,
          weight: "bold",
        )[THÀNH PHỐ HỒ CHÍ MINH]#linebreak()#text(
          size: 11.5pt,
          weight: "bold",
        )[THÁNG 08 NĂM 2026]]
    ]
  ]
  #pagebreak()
]

#let inner-cover() = [
  #set page(numbering: none, footer: none)
  #identity() #v(0.28cm) #title-rule(width: 5cm) #v(0.42cm) #course-band()
  #v(0.52cm) #title-block() #v(0.50cm)
  #callout(
    [Thông tin đề tài],
    [Đề tài thuộc hướng AI nhúng cho IoT thông minh, kết hợp node đo lường NodeMCU-32S và node thị giác ESP32-CAM. Phạm vi báo cáo là thiết kế, mã nguồn, bằng chứng build/giao diện hiện có và kế hoạch kiểm chứng trên phần cứng. @vedc2026],
    kind: "scope",
  )
  #v(0.45cm) #people() #v(1fr)
  #align(center)[#text(
    size: 11.5pt,
    weight: "bold",
  )[Thành phố Hồ Chí Minh — tháng 08 năm 2026]]
  #pagebreak()
]

#let cover-pages() = [#outer-cover() #inner-cover()]
