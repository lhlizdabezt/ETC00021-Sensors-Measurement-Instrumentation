#import "../config.typ": amber, meta, navy, teal

#let cover-page() = [
  #set page(numbering: none, header: none, footer: none, margin: 1.45cm)
  #rect(
    width: 100%,
    height: 100%,
    stroke: 3.3pt + navy,
    inset: 7pt,
    [
      #rect(
        width: 100%,
        height: 100%,
        stroke: 0.9pt + teal,
        inset: 17pt,
        [
          #align(center)[
            #stack(
              dir: ttb,
              spacing: 0.10cm,
              text(11.8pt, weight: "bold")[#meta.university_top],
              text(11.8pt, weight: "bold")[#meta.university_name],
              text(11.8pt, weight: "bold")[#meta.faculty_name],
              text(11.8pt, weight: "bold")[#meta.department_name],
            )
          ]

          #v(0.42cm)
          #align(center)[#rect(width: 4.3cm, height: 0.7pt, fill: amber)]
          #v(0.34cm)
          #align(center)[#text(
            15pt,
            weight: "bold",
            fill: navy,
          )[#meta.report_type]]
          #v(0.12cm)
          #align(center)[#text(
            12.5pt,
            weight: "bold",
          )[Học phần: #meta.course_name]]
          #align(center)[#text(12pt)[Lớp: #meta.class_name]]

          #v(0.53cm)
          #align(center)[
            #pad(left: 0.55cm, right: 0.55cm)[
              #text(17pt, weight: "bold", fill: navy)[#meta.title_upper]
            ]
          ]
          #v(0.22cm)
          #align(center)[#rect(width: 11.5cm, height: 0.8pt, fill: teal)]

          #v(0.38cm)
          #align(center)[
            #image("../assets/bpw34_product.jpg", height: 3.0cm, fit: "contain")
          ]
          #align(center)[#text(
            10.3pt,
            style: "italic",
            fill: rgb("#5f6b76"),
          )[Silicon PIN photodiode BPW34 — Vishay Semiconductors]]

          #v(0.40cm)
          #grid(
            columns: (4.2cm, 0.32cm, 1fr),
            row-gutter: 0.17cm,
            [#text(weight: "bold")[Giảng viên]], [:], [#meta.lecturer],
            [#text(weight: "bold")[Sinh viên thực hiện]], [:], [#meta.student],
            [#text(weight: "bold")[Mã số sinh viên]], [:], [#meta.student_id],
            [#text(weight: "bold")[Email]], [:], [#meta.email],
          )

          #v(1fr)
          #align(center)[
            #text(11.8pt, weight: "bold")[#meta.city — #meta.month_year]
          ]
        ],
      )
    ],
  )
  #pagebreak()
]
