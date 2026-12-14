#import "../../lib.typ": *

#show: presentation-theme.with(
  title: [Citations, Annotations, and 4:3 Layout],
  author: [Author],
  aspect-ratio: "4-3",
  section-slides: false,
  accent: rgb("#00561F"),
)

#title-slide()

= Results

== Direct labeling and footnote citations
#lead[Direct labels eliminate legend lookup while footnotes preserve full citations#footcite(<doe2024>)]

#align(center, annotate(
  rect(width: 260pt, height: 140pt, fill: palette.surface, stroke: 0.6pt + palette.rule),
  (x: 25%, y: 35%, dx: -60pt, dy: -24pt, label: [Inlet boundary]),
  (x: 72%, y: 60%, dx: 64pt, dy: 24pt, label: [Measurement plane]),
))

#focus-slide[High data-ink ratio lets complex evidence speak for itself.]

#bibliography-slide(bib: read("refs.bib"))
