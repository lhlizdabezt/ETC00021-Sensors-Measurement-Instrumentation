#let meta = (
  university_top: "ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH",
  university_name: "TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN",
  faculty_name: "KHOA ĐIỆN TỬ VIỄN THÔNG",
  department_name: "BỘ MÔN ĐIỆN TỬ",
  course_name: "CẢM BIẾN, ĐO, MÁY ĐO",
  class_name: "24DTV_DKD3",
  report_type: "BÁO CÁO BÀI TẬP",
  title: "Photodiode: phân tích datasheet BPW34 và ứng dụng trong công nghiệp",
  title_upper: "PHOTODIODE: PHÂN TÍCH DATASHEET BPW34 VÀ ỨNG DỤNG TRONG CÔNG NGHIỆP",
  lecturer: "ThS. Lê Trung Khanh",
  student: "Lương Hải Long",
  student_id: "22207056",
  email: "22207056@student.hcmus.edu.vn",
  city: "Thành phố Hồ Chí Minh",
  month_year: "Tháng 7 năm 2026",
)

#let navy = rgb("#12355b")
#let teal = rgb("#1f7a8c")
#let amber = rgb("#e3a008")
#let ink = rgb("#17212b")
#let muted = rgb("#5f6b76")
#let pale-blue = rgb("#eef4f7")
#let pale-amber = rgb("#fff6d8")
#let rule-gray = rgb("#aebbc5")

#let body-leading = 0.84em

#let page-footer = context [
  #set text(size: 9.3pt, fill: muted)
  #grid(
    columns: (1fr, auto, 1fr),
    [#meta.student_id],
    [#counter(page).display()],
    [#align(right)[#meta.class_name]],
  )
]

#let title-rule(width: 5cm, thickness: 0.7pt, color: navy) = align(center)[
  #rect(width: width, height: thickness, fill: color)
]

#let centered-title(body) = [
  #align(center)[#text(16pt, weight: "bold", fill: navy)[#body]]
  #v(0.12cm)
  #title-rule()
  #v(0.22cm)
]

#let outline-entry(body) = [
  #{
    show heading: none
    heading(numbering: none)[#body]
  }
]

#let noindent(body) = [
  #set par(first-line-indent: 0pt)
  #body
]

#let compact(body) = [
  #set par(first-line-indent: 0pt, leading: 0.73em)
  #body
]

#let callout(title, body, tone: "blue") = {
  let palette = if tone == "amber" {
    (fill: pale-amber, stroke: amber, title: rgb("#7a5200"))
  } else if tone == "gray" {
    (fill: luma(247), stroke: rule-gray, title: ink)
  } else {
    (fill: pale-blue, stroke: teal, title: navy)
  }
  block(
    width: 100%,
    inset: (left: 11pt, right: 11pt, top: 9pt, bottom: 9pt),
    fill: palette.fill,
    stroke: (
      left: 2.2pt + palette.stroke,
      rest: 0.45pt + palette.stroke.lighten(35%),
    ),
    radius: 3pt,
    breakable: true,
    [
      #set par(first-line-indent: 0pt, justify: true)
      #text(weight: "bold", fill: palette.title)[#title]
      #v(0.07cm)
      #body
    ],
  )
}

#let result-box(title, body) = block(
  width: 100%,
  inset: 11pt,
  fill: pale-amber,
  stroke: 1.1pt + amber,
  radius: 4pt,
  breakable: true,
  [
    #set par(first-line-indent: 0pt, justify: true)
    #align(center)[#text(weight: "bold", fill: rgb("#6c4900"))[#title]]
    #v(0.08cm)
    #body
  ],
)

#let source-note(body) = align(center)[
  #set par(first-line-indent: 0pt, justify: false)
  #text(size: 9.5pt, style: "italic", fill: muted)[#body]
]

#let photo(path, caption, width: 82%, source: none, alt: none) = figure(
  align(center)[
    #image(path, width: width, fit: "contain")
    #if source != none {
      v(0.08cm)
      source-note(source)
    }
  ],
  kind: image,
  caption: caption,
  alt: alt,
)

#let photo-two(
  path-a,
  path-b,
  caption,
  width-a: 1fr,
  width-b: 1fr,
  source: none,
  alt: none,
) = figure(
  align(center)[
    #grid(
      columns: (width-a, width-b),
      gutter: 0.42cm,
      align(center)[#image(path-a, width: 100%, fit: "contain")],
      align(center)[#image(path-b, width: 100%, fit: "contain")],
    )
    #if source != none {
      v(0.08cm)
      source-note(source)
    }
  ],
  kind: image,
  caption: caption,
  alt: alt,
)

#let tbl(body, caption) = figure(
  body,
  kind: table,
  caption: caption,
)

#let th(body) = [
  #set par(first-line-indent: 0pt, justify: false, leading: 0.72em)
  #align(center)[#text(weight: "bold", fill: navy)[#body]]
]

#let td(body, align-value: left) = [
  #set par(first-line-indent: 0pt, justify: true, leading: 0.76em)
  #align(align-value)[#body]
]

#let formula-note(body) = block(
  width: 100%,
  inset: (x: 10pt, y: 8pt),
  fill: luma(249),
  stroke: 0.55pt + rule-gray,
  radius: 3pt,
  breakable: true,
  [
    #set par(first-line-indent: 0pt, justify: true)
    #body
  ],
)
