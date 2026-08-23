#let meta = (
  university: "ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH",
  school: "TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN",
  faculty: "KHOA ĐIỆN TỬ - VIỄN THÔNG",
  course: "CẢM BIẾN, ĐO, MÁY ĐO",
  class: "24DTV_DKD3",
  supervisor: "ThS. LÊ TRUNG KHANH",
  topic: "AGRIEYE – HỆ THỐNG GIÁM SÁT MÔI TRƯỜNG VÀ NHẬN DIỆN BỆNH LÁ CÂY TẠI BIÊN",
  title-en: "AgriEye: An Edge System for Environmental Monitoring and Plant-Leaf Disease Recognition",
  city: "Thành phố Hồ Chí Minh",
  year: "2026",
)

#let members = (
  (id: "22207056", name: "LƯƠNG HẢI LONG"),
  (id: "24207024", name: "NGUYỄN TUẤN KIỆT"),
  (id: "24207008", name: "TRẦN TẤN ĐẠT"),
)

#let ink = rgb("#15181D")
#let navy = rgb("#0B3B73")
#let blue = rgb("#0758B8")
#let blue-soft = rgb("#EEF5FF")
#let green = rgb("#146C43")
#let green-soft = rgb("#EDF8F1")
#let amber = rgb("#8A5700")
#let amber-soft = rgb("#FFF7E7")
#let gray-1 = luma(98%)
#let gray-2 = luma(95%)
#let gray-3 = luma(88%)
#let gray-4 = luma(46%)
#let rule = 0.55pt + ink
#let body-leading = 0.50em
#let page-footer = context align(right)[#counter(page).display()]

#let noindent(body) = [
  #set par(first-line-indent: 0pt)
  #body
]

// Narrow table columns must not inherit fully justified body paragraphs;
// otherwise Vietnamese word spacing becomes visibly uneven.
#show table.cell: it => {
  set par(first-line-indent: 0pt, justify: false)
  it
}

#let title-rule(width: 5.6cm, thickness: 0.7pt) = [
  #align(center)[#rect(width: width, height: thickness, fill: ink)]
]

#let unnumbered-chapter(title) = [
  #pagebreak(weak: true)
  #{
    show heading: none
    heading(numbering: none)[#title]
  }
  #align(center)[#text(16pt, weight: "bold")[#title]]
  #v(0.12cm)
  #title-rule()
  #v(0.22cm)
]

#let inline-code(body) = box(
  fill: gray-2,
  stroke: 0.4pt + gray-3,
  inset: (x: 3pt, y: 1pt),
  outset: (y: 2pt),
  radius: 1.5pt,
)[#text(font: ("Cascadia Mono", "Consolas"), size: 0.88em)[#body]]

#let callout(title, body, kind: "note") = {
  let fill-color = if kind == "scope" { blue-soft } else if kind == "warning" {
    amber-soft
  } else { gray-1 }
  let marker = if kind == "scope" { [EVIDENCE SCOPE] } else if (
    kind == "warning"
  ) { [LƯU Ý] } else { [GHI CHÚ] }
  block(
    width: 100%,
    inset: (x: 10pt, y: 8pt),
    fill: fill-color,
    stroke: rule,
    radius: 1.5pt,
    breakable: true,
  )[
    #set par(first-line-indent: 0pt, justify: true)
    #text(size: 8.2pt, weight: "bold", fill: blue)[#marker] #h(8pt) #text(
      weight: "bold",
    )[#title]
    #v(3pt) #body
  ]
}

#let chapter-title(title) = [
  #pagebreak(weak: true)
  #align(center)[#text(15.5pt, weight: "bold")[#title]]
  #v(4pt)
  #align(center)[#line(length: 6.6cm, stroke: 0.8pt + navy)]
  #v(7pt)
]

#let unnumbered(title) = [
  #pagebreak(weak: true)
  #chapter-title(title)
]

#let caption-style(caption) = [
  #set par(first-line-indent: 0pt, justify: false, leading: 0.50em)
  #text(size: 13pt)[
    #text(weight: "bold")[#caption.supplement #caption.counter.display(
        caption.numbering,
      )]
    #caption.separator#caption.body
  ]
]

#let fig(body, caption) = figure(
  body,
  kind: image,
  supplement: [Hình],
  caption: caption,
)

#let tbl(body, caption) = figure(
  body,
  kind: table,
  supplement: [Bảng],
  caption: caption,
)

#let image-fit(path, height: auto) = align(center)[
  #image(path, width: 100%, height: height, fit: "contain")
]

#let framed-image(path, height: auto) = block(
  width: 100%,
  inset: 4pt,
  fill: white,
  stroke: 0.45pt + gray-3,
)[#image-fit(path, height: height)]

// Dùng cho ảnh ngang có chủ thể nhỏ: giữ một ảnh duy nhất, phóng theo bề ngang
// và cắt phần rìa thừa thay vì thu nhỏ chủ thể đến mức khó kiểm tra.
#let framed-image-cover(path, height) = block(
  width: 100%,
  inset: 4pt,
  fill: white,
  stroke: 0.45pt + gray-3,
)[
  #align(center)[#image(path, width: 100%, height: height, fit: "cover")]
]

#let note(title, body, tone: "blue") = {
  let fill = if tone == "green" { green-soft } else if tone == "amber" {
    amber-soft
  } else { blue-soft }
  let marker = if tone == "green" { "KẾT QUẢ" } else if tone == "amber" {
    "GIỚI HẠN"
  } else { "GHI CHÚ KỸ THUẬT" }
  block(
    width: 100%,
    inset: (x: 10pt, y: 8pt),
    fill: fill,
    stroke: 0.45pt + ink,
    radius: 2pt,
    breakable: true,
  )[
    #set par(first-line-indent: 0pt, justify: true)
    #text(size: 8.7pt, weight: "bold", fill: navy)[#marker]
    #h(8pt)
    #text(weight: "bold")[#title]
    #v(3pt)
    #body
  ]
}

#let status(body, tone: "neutral") = {
  let fill = if tone == "pass" { green-soft } else if tone == "pending" {
    amber-soft
  } else { gray-2 }
  box(inset: (x: 5pt, y: 2pt), fill: fill, stroke: 0.4pt + gray-4, radius: 2pt)[
    #set par(first-line-indent: 0pt)
    #text(size: 8.4pt, weight: "bold")[#body]
  ]
}

#let cell-head(body) = [
  #set par(first-line-indent: 0pt, justify: false)
  #text(weight: "bold")[#body]
]

#let cell(body) = [
  #set par(first-line-indent: 0pt, justify: false)
  #body
]

#let standard-table(columns: (), ..children) = table(
  columns: columns,
  stroke: 0.45pt + ink,
  inset: (x: 6pt, y: 5pt),
  fill: (_, y) => if y == 0 { gray-2 },
  ..children,
)

#let stage(title, subtitle: none, fill: white) = block(
  inset: (x: 5pt, y: 7pt),
  stroke: 0.55pt + navy,
  fill: fill,
  radius: 2pt,
  width: 100%,
)[
  #set par(first-line-indent: 0pt, justify: false)
  #align(center)[
    #text(size: 9pt, weight: "bold")[#title]
    #if subtitle != none [#v(2pt) #text(size: 7.7pt)[#subtitle]]
  ]
]

#let system-diagram() = fig(
  block(width: 100%, inset: 8pt, stroke: 0.55pt + navy, fill: gray-1)[
    #grid(
      columns: (1.15fr, auto, 1.3fr, auto, 1.15fr),
      column-gutter: 6pt,
      align: center + horizon,
      stage(
        [MKE-S13 + MKE-S12 + BH1750],
        subtitle: [ADC và I²C; dữ liệu môi trường],
      ),
      [→],
      stage(
        [NodeMCU-32S],
        subtitle: [lọc, hiệu chuẩn, OLED SH1106; chu kỳ 500 ms],
        fill: green-soft,
      ),
      [→],
      stage([Hiển thị cục bộ], subtitle: [độ ẩm đất, mưa, độ rọi]),
    )
    #v(12pt)
    #grid(
      columns: (1.15fr, auto, 1.3fr, auto, 1.15fr),
      column-gutter: 6pt,
      align: center + horizon,
      stage([OV2640], subtitle: [JPEG VGA, khung lá trung tâm]),
      [→],
      stage(
        [ESP32-CAM],
        subtitle: [crop → resize $96 times 96$ → TFLite Micro INT8],
        fill: blue-soft,
      ),
      [→],
      stage(
        [Web camera + AI và microSD],
        subtitle: [kết quả phân loại; nhật ký ảnh],
      ),
    )
    #v(7pt)
    #align(center)[#status(
      [Không truyền telemetry cảm biến sang ESP32-CAM trong cấu hình hiện hành.],
      tone: "pending",
    )]
  ],
  [Kiến trúc triển khai hiện hành của AgriEye. Hai luồng tác vụ được tách để tránh web camera cạnh tranh chu kỳ đọc cảm biến. Nguồn: Nhóm thực hiện, tổng hợp từ cấu hình firmware.],
)

#let ai-pipeline() = fig(
  block(width: 100%, inset: 8pt, stroke: 0.55pt + navy, fill: gray-1)[
    #grid(
      columns: (1fr, auto, 1fr, auto, 1fr, auto, 1fr),
      column-gutter: 4pt,
      align: center + horizon,
      stage([JPEG VGA], subtitle: [$640 times 480$]),
      [→],
      stage([Crop vuông], subtitle: [vùng lá trung tâm]),
      [→],
      stage([Bilinear resize], subtitle: [$96 times 96 times 3$]),
      [→],
      stage(
        [INT8 inference],
        subtitle: [38 lớp + nhãn tiếng Việt],
        fill: blue-soft,
      ),
    )
    #v(7pt)
    #align(center)[#status(
      [Mẫu khó được ghi microSD để con người xác nhận nhãn trước khi tái huấn luyện.],
      tone: "neutral",
    )]
  ],
  [Chuỗi xử lý thị giác tại biên. Phần mô hình không được xem là chẩn đoán nông học độc lập; kết quả có độ tin cậy thấp phải được kiểm chứng bằng quan sát chuyên môn. Nguồn: Nhóm thực hiện.],
)

#let measurement-diagram() = fig(
  block(width: 100%, inset: 8pt, stroke: 0.55pt + navy, fill: gray-1)[
    #grid(
      columns: (1fr, auto, 1fr, auto, 1fr, auto, 1fr),
      column-gutter: 4pt,
      align: center + horizon,
      stage([Đại lượng vật lý], subtitle: [ẩm đất, nước mưa, độ rọi]),
      [→],
      stage([Cảm biến], subtitle: [MKE-S13, MKE-S12, BH1750]),
      [→],
      stage([Thu nhận], subtitle: [ADC 12 bit / I²C]),
      [→],
      stage(
        [Lọc và quy đổi],
        subtitle: [lọc theo từng kênh, hiệu chuẩn],
        fill: green-soft,
      ),
    )
    #v(9pt)
    #align(
      center,
    )[#stage(
      [OLED SH1106],
      subtitle: [kết quả theo đơn vị % và lx],
      fill: blue-soft,
    )]
  ],
  [Chuỗi đo lường của NodeMCU-32S, với việc hiệu chuẩn trên chính đầu dò là điều kiện để diễn giải phần trăm. Nguồn: Nhóm thực hiện.],
)

// Code listings are chunked deliberately: a single `raw` block cannot split
// across pages reliably, especially for the ESP32-CAM sketch.  The range in
// the heading keeps every printed fragment traceable to its original lines.
#let code-file(path, label, language: "cpp", chunk-size: 32) = {
  let lines = read(path).split("\n")
  let page-count = calc.ceil(lines.len() / chunk-size)
  let effective-size = calc.ceil(lines.len() / page-count)
  for start in range(lines.len()) {
    if calc.rem(start, effective-size) == 0 {
      let end = calc.min(start + effective-size, lines.len())
      if start > 0 {
        pagebreak()
      }
      block[
        #set par(first-line-indent: 0pt)
        *#label* #text(size: 9pt, fill: gray-4)[(dòng #str(start + 1)–#str(end))]
      ]
      // Appendix listings use a compact monospaced setting so one labelled
      // fragment remains intact on a single A4 page.
      text(size: 8pt)[
        #raw(lines.slice(start, end).join("\n"), block: true, lang: language)
      ]
    }
  }
}

// Curated appendix listing: only the line range that explains a technical
// decision is printed.  This preserves traceability without turning the
// report into a full source-code dump.
#let code-excerpt(
  path,
  label,
  start-line,
  end-line,
  language: "cpp",
  chunk-size: 30,
) = {
  let all-lines = read(path).split("\n")
  let lines = all-lines.slice(start-line - 1, end-line)
  let page-count = calc.ceil(lines.len() / chunk-size)
  let effective-size = calc.ceil(lines.len() / page-count)
  for start in range(lines.len()) {
    if calc.rem(start, effective-size) == 0 {
      let end = calc.min(start + effective-size, lines.len())
      if start > 0 {
        pagebreak()
      }
      block[
        #set par(first-line-indent: 0pt)
        *#label* #text(size: 10pt, fill: gray-4)[(dòng #str(start-line + start)–#str(start-line + end - 1))]
      ]
      text(size: 8pt)[
        #raw(lines.slice(start, end).join("\n"), block: true, lang: language)
      ]
    }
  }
}

#let pseudocode(title, body) = block(
  width: 100%,
  breakable: true,
  inset: (x: 10pt, y: 8pt),
  fill: gray-1,
  stroke: 0.55pt + gray-4,
  radius: 1.5pt,
)[
  #set par(first-line-indent: 0pt, justify: false, leading: 0.42em)
  #text(size: 12.5pt, weight: "bold", fill: navy)[#title]
  #v(5pt)
  #body
]

#let cover(kind: "BÁO CÁO ĐỒ ÁN CUỐI KỲ", individual: none) = [
  #set par(first-line-indent: 0pt, justify: false)
  #align(center)[
    #text(13pt, weight: "bold")[#meta.university]
    #v(3pt)
    #text(13pt, weight: "bold")[#meta.school]
    #v(3pt)
    #text(13pt, weight: "bold")[#meta.faculty]
    #v(1.7cm)
    #text(15pt, weight: "bold")[#kind]
    #v(0.65cm)
    #text(17pt, weight: "bold", fill: navy)[#meta.topic]
    #v(0.35cm)
    #text(12.5pt, style: "italic")[#meta.title-en]
    #v(1.2cm)
    #if individual != none [
      #text(13pt, weight: "bold")[SINH VIÊN: #individual.name]
      #v(5pt)
      #text(13pt)[MSSV: #individual.id]
      #v(0.8cm)
    ] else [
      #text(12pt, weight: "bold")[NHÓM THỰC HIỆN]
      #v(7pt)
      #block(width: 10cm)[
        #grid(
          columns: (auto, 1fr),
          column-gutter: 10pt,
          row-gutter: 3pt,
          align: left,
          [1.], [LƯƠNG HẢI LONG — 22207056],
          [2.], [NGUYỄN TUẤN KIỆT — 24207024],
          [3.], [TRẦN TẤN ĐẠT — 24207008],
        )
      ]
      #v(0.8cm)
    ]
    #text(12pt)[Giảng viên phụ trách: #meta.supervisor]
    #v(1.5cm)
    #text(12pt)[Học phần: #meta.course]
    #v(3pt)
    #text(12pt)[Lớp: #meta.class]
    #v(2.0cm)
    #text(12pt)[#meta.city, #meta.year]
  ]
  #pagebreak()
]

#let inner-cover(kind: "BÁO CÁO ĐỒ ÁN CUỐI KỲ", individual: none) = [
  #set par(first-line-indent: 0pt, justify: false)
  #align(center)[
    #text(13pt, weight: "bold")[#meta.university]
    #v(3pt)
    #text(13pt, weight: "bold")[#meta.school]
    #v(3pt)
    #text(13pt, weight: "bold")[#meta.faculty]
    #v(1.1cm)
    #text(14pt, weight: "bold")[#kind]
    #v(0.65cm)
    #text(15.5pt, weight: "bold", fill: navy)[#meta.topic]
    #v(0.2cm)
    #text(11.5pt, style: "italic")[#meta.title-en]
  ]
  #v(1.3cm)
  #if individual != none [
    *Sinh viên thực hiện:* #individual.name \
    *Mã số sinh viên:* #individual.id \
  ] else [
    *Nhóm thực hiện:* Lương Hải Long (22207056); Nguyễn Tuấn Kiệt (24207024); Trần Tấn Đạt (24207008). \
  ]
  *Học phần:* #meta.course — lớp #meta.class \
  *Giảng viên phụ trách:* #meta.supervisor \
  *Năm học:* 2025–2026 \
  #v(6.6cm)
  #align(center)[#text(12pt)[#meta.city, #meta.year]]
  #pagebreak()
]

#let setup-report() = {
  set document(title: meta.topic, author: members.map(m => m.name).join(", "))
  set page(paper: "a4", margin: (
    top: 2cm,
    bottom: 2cm,
    left: 2.5cm,
    right: 2cm,
  ))
  set text(font: ("Times New Roman", "Noto Serif"), size: 13pt, lang: "vi")
  set par(justify: true, leading: 0.5em, first-line-indent: 1.25cm)
  set heading(numbering: "1.1.1")
  set figure(gap: 0.32em)
  set figure.caption(separator: [: ])
  show figure.caption: caption-style
  show link: set text(fill: blue)
  show link: underline
  show ref: it => {
    set text(fill: blue)
    it
  }
  show cite: it => {
    show regex("[0-9]+"): set text(fill: blue)
    it
  }
  show heading.where(level: 1): it => [
    #pagebreak(weak: true)
    #v(4pt)
    #align(center)[#text(
      15pt,
      weight: "bold",
    )[CHƯƠNG #counter(heading).display()]]
    #v(3pt)
    #align(center)[#text(14pt, weight: "bold")[#it.body]]
    #v(5pt)
    #align(center)[#line(length: 6.8cm, stroke: 0.7pt + navy)]
    #v(9pt)
  ]
  show heading.where(level: 2): it => block(width: 100%)[
    #set par(first-line-indent: 0pt, justify: false)
    #v(6pt)
    #text(13.5pt, weight: "bold")[#counter(heading).display(). #it.body]
    #v(3pt)
  ]
  show heading.where(level: 3): it => block(width: 100%)[
    #set par(first-line-indent: 0pt, justify: false)
    #v(4pt)
    #text(
      13pt,
      weight: "bold",
      style: "italic",
    )[#counter(heading).display(). #it.body]
    #v(2pt)
  ]
  set math.equation(numbering: "(1)")
}
