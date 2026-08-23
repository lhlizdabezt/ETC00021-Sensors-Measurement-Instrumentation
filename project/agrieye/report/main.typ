#import "config.typ": *
#import "src/00_cover.typ": cover-pages
#import "src/01_front_matter.typ": *
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

#set document(
  title: meta.topic,
  author: members.map(m => m.name).join(", "),
  keywords: ("AIoT", "ESP32-CAM", "BH1750", "TinyML", "cảm biến", "đo lường"),
)

// Quy định Khoa ĐTVT: A4, Times New Roman 13 pt, giãn dòng 1,5,
// lề trái 2,5 cm; ba lề còn lại 2 cm. @faculty2023
#set page(paper: "a4", margin: (top: 2cm, bottom: 2cm, left: 2.5cm, right: 2cm))
#set text(
  font: "Times New Roman",
  size: 13pt,
  lang: "vi",
  top-edge: 0.8em,
  bottom-edge: -0.2em,
)
#set par(justify: true, leading: 0.50em, first-line-indent: (
  amount: 1.25cm,
  all: true,
))
#set heading(numbering: "1.1.1")
#set math.equation(numbering: "(1)")
#set figure(gap: 0.32em)
#set figure.caption(separator: [: ])

#show: codly-init.with()
#codly(
  languages: codly-languages,
  stroke: 0.55pt + gray-4,
  radius: 2pt,
  fill: gray-1,
)
#show raw.where(block: false): inline-code
#show link: set text(fill: blue)
#show link: underline
#show ref: it => {
  if it.element == none { return it }
  set text(fill: blue)
  it
}
#show cite: it => {
  show regex("[0-9]+"): set text(fill: blue)
  it
}
#show figure.caption: caption-style

#show heading.where(level: 1): it => [
  #pagebreak(weak: true)
  #v(0.04cm)
  #align(center)[#text(
    16pt,
    weight: "bold",
  )[CHƯƠNG #counter(heading).display()]]
  #v(0.10cm)
  #align(center)[#text(15pt, weight: "bold")[#it.body]]
  #v(0.12cm)
  #align(center)[#rect(width: 7cm, height: 0.7pt, fill: ink)]
  #v(0.20cm)
]
#show heading.where(level: 2): it => block(width: 100%, breakable: true)[
  #set par(first-line-indent: 0pt, justify: false)
  #v(0.09cm)
  #text(13.5pt, weight: "bold")[#counter(heading).display(). #it.body]
  #v(0.04cm)
]
#show heading.where(level: 3): it => block(width: 100%, breakable: true)[
  #set par(first-line-indent: 0pt, justify: false)
  #v(0.05cm)
  #text(
    13pt,
    weight: "bold",
    style: "italic",
  )[#counter(heading).display(). #it.body]
  #v(0.02cm)
]

#cover-pages()
#set page(numbering: "i", footer: page-footer)
#counter(page).update(1)
#acknowledgements-page()
#commitment-page()
#abstract-vi-page()
#abstract-en-page()

#unnumbered-chapter([MỤC LỤC])
#{
  set text(size: 13pt)
  set par(leading: 0.50em, first-line-indent: 0pt)
  outline(title: none, depth: 3)
}
#pagebreak()
#abbreviations-page()
#unnumbered-chapter([DANH SÁCH HÌNH])
#{
  set text(size: 13pt)
  set par(leading: 0.50em, first-line-indent: 0pt)
  outline(title: none, target: figure.where(kind: image))
}
#pagebreak()
#unnumbered-chapter([DANH SÁCH BẢNG])
#{
  set text(size: 13pt)
  set par(leading: 0.50em, first-line-indent: 0pt)
  outline(title: none, target: figure.where(kind: table))
}
#pagebreak()

#set page(numbering: "1", footer: page-footer)
#counter(page).update(1)
#counter(heading).update(0)
#include "src/02_introduction.typ"
#include "src/03_system_architecture.typ"
#include "src/04_measurement_ai.typ"
#include "src/05_evidence_scope.typ"
#include "src/06_conclusion.typ"

#pagebreak()
#unnumbered-chapter([TÀI LIỆU THAM KHẢO])
#{
  set text(size: 13pt)
  set par(leading: 0.50em, first-line-indent: 0pt)
  bibliography("references.bib", style: "ieee", title: none, full: true)
}
#include "src/08_appendices.typ"
