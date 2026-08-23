#import "config.typ": *
#import "src/00_cover.typ": cover-page
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

#set document(title: meta.title, author: meta.student)
#set page(paper: "a4")
#set text(
  font: "Times New Roman",
  size: 13pt,
  lang: "vi",
  fill: ink,
  top-edge: 0.82em,
  bottom-edge: -0.18em,
)
#set par(
  justify: true,
  leading: body-leading,
  first-line-indent: (amount: 1.15cm, all: true),
)
#set list(indent: 1.05cm, body-indent: 0.42cm, spacing: 0.18em)
#set enum(indent: 1.05cm, body-indent: 0.42cm, spacing: 0.18em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: [Phương trình])
#set figure.caption(separator: [: ])

#show: codly-init.with()
#codly(
  languages: codly-languages,
  stroke: 0.55pt + rule-gray,
  radius: 4pt,
  zebra-fill: luma(250),
  smart-indent: true,
)

#show link: set text(fill: rgb("#003ab8"))
#show link: underline
#show ref: it => {
  if it.element == none { return it }
  set text(fill: rgb("#003ab8"))
  it
}
#show cite: it => {
  show regex("\d+"): set text(fill: rgb("#003ab8"))
  it
}
#show raw.where(block: false): box.with(
  fill: luma(242),
  stroke: luma(215),
  inset: (x: 3pt, y: 1pt),
  outset: (y: 3pt),
  radius: 3pt,
)

#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: table): set block(breakable: true)
#show figure.caption: caption => [
  #set par(first-line-indent: 0pt, justify: false, leading: 0.72em)
  #align(center)[
    #context text(weight: "bold", size: 11.2pt, fill: navy)[
      #caption.supplement #caption.counter.display(
        caption.numbering,
      )#caption.separator#caption.body
    ]
  ]
  #v(0.22cm)
]

#show heading.where(level: 1): it => [
  #pagebreak(weak: true)
  #v(0.06cm)
  #align(center)[#text(
    13.5pt,
    weight: "bold",
    fill: teal,
  )[CHƯƠNG #counter(heading).display()]]
  #v(0.08cm)
  #align(center)[#text(15.5pt, weight: "bold", fill: navy)[#it.body]]
  #v(0.11cm)
  #title-rule(width: 7.2cm, thickness: 0.8pt, color: amber)
  #v(0.25cm)
]

#show heading.where(level: 2): it => block(
  width: 100%,
  breakable: true,
  [
    #set par(first-line-indent: 0pt, justify: false)
    #v(0.13cm)
    #text(
      13.6pt,
      weight: "bold",
      fill: navy,
    )[#counter(heading).display(). #it.body]
    #v(0.05cm)
  ],
)

#show heading.where(level: 3): it => block(
  width: 100%,
  breakable: true,
  [
    #set par(first-line-indent: 0pt, justify: false)
    #v(0.08cm)
    #text(
      13.1pt,
      weight: "bold",
      fill: teal,
    )[#counter(heading).display(). #it.body]
    #v(0.03cm)
  ],
)

#cover-page()

#set page(
  paper: "a4",
  margin: (top: 2.0cm, bottom: 1.8cm, left: 2.5cm, right: 2.0cm),
  header: context [
    #set text(size: 9.2pt, style: "italic", fill: muted)
    #grid(
      columns: (1fr, 1fr),
      [#meta.course_name], [#align(right)[Photodiode BPW34]],
    )
    #v(0.05cm)
    #line(length: 100%, stroke: 0.45pt + rule-gray)
  ],
  footer: page-footer,
  numbering: "i",
)
#counter(page).update(1)

#outline-entry([Mục lục])
#centered-title([MỤC LỤC])
#outline(title: none, depth: 3)
#pagebreak()

#outline-entry([Danh mục hình và bảng])
#centered-title([DANH MỤC HÌNH VÀ BẢNG])
#text(weight: "bold", fill: navy)[Danh mục hình]
#v(0.06cm)
#outline(title: none, target: figure.where(kind: image))
#v(0.28cm)
#text(weight: "bold", fill: navy)[Danh mục bảng]
#v(0.06cm)
#outline(title: none, target: figure.where(kind: table))
#pagebreak()

#set page(numbering: "1", footer: page-footer)
#counter(page).update(1)
#counter(heading).update(0)

#include "src/01_co_so.typ"
#include "src/02_datasheet.typ"
#include "src/03_mach_do.typ"
#include "src/04_ung_dung.typ"
#include "src/05_ket_luan.typ"

#pagebreak()
#outline-entry([Tài liệu tham khảo])
#centered-title([TÀI LIỆU THAM KHẢO])
#block(width: 100%)[
  #set text(size: 10.5pt)
  #set par(first-line-indent: 0pt, leading: 0.55em)
  #bibliography("tai_lieu_tham_khao.bib", style: "ieee", title: none)
]
