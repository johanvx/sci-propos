// Build: typst compile main.typ
// Handout with speaker notes: typst compile --input handout=notes main.typ handout.pdf
#import "@preview/sci-propos-presentation:0.2.0": *

#show: presentation-theme.with(
  title: [Presentation Title],
  author: [Author Name],
  institution: [Department, Institution],
  date: datetime.today(),
  lang: "en",              // "en" or "zh-Hans"
  style: "sans",           // "sans" or "serif"
  // accent: rgb("#00561F"), // optional single institutional color (default: pure black)
  // logo: image("logo.svg"),
  // section-slides: false,  // set false for short talks without divider slides
)

#title-slide()

#outline-slide()

= Background

== Motivation
#lead[Optional concise takeaway beneath the title]

- State the core problem clearly and concisely.
- Keep visual evidence and formulas at full scale.
- Cite sources directly with `#footnote[...]` or `#footcite(<key>)`.

= Method

== Model and discretization

#cols(ratios: (1.2fr, 1fr), align: left + horizon)[
  $ frac(partial u, partial t) + nabla dot bold(F)(u) = S(u) $

  #callout(title: [Key property])[
    Second-order accuracy in space and time with local conservation.
  ]
][
  - Structured or unstructured mesh
  - Implicit time integration
  - Direct comparison against reference solution
]

= Results

== Convergence comparison

#align(center, table(
  columns: 4,
  align: (left, right, right, right),
  table.header([Method], [Steps], [$L_2$ Error], [Time (s)]),
  [Scheme A], [12 800], [$1.0 times 10^(-3)$], [4.1],
  [Scheme B], [6 400], [$9.0 times 10^(-4)$], [3.2],
  [Proposed], [3 200], [$9.5 times 10^(-4)$], [1.9],
))

#closing-slide(title: [Summary], contact: [author\@institution.edu])[
  - First key result with quantitative metric.
  - Second key result and practical implication.
  - Next step or open question for discussion.
]

#show: appendix

== Backup: sensitivity check
Additional figures or tables for Q&A do not inflate the slide count.
