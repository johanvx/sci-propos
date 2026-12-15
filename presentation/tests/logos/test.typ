#import "../../lib.typ": *

#let mark(label, w: 60pt, h: 24pt) = rect(
  width: w, height: h, stroke: 0.75pt + luma(60), fill: luma(248),
  align(center + horizon, text(size: 10pt, weight: "bold", label)),
)

#show: presentation-theme.with(
  title: [Multi-Institution Joint Review],
  author: [Research Team],
  date: datetime(year: 2026, month: 12, day: 11),
  logo: mark([Univ A]),
  logo-on: "content",
  footer-left: mark([Lab B], w: 54pt, h: 24pt),
  title-logos: (
    items: (mark([Lab A], w: 68pt), mark([Univ B], w: 50pt), mark([Center C], w: 80pt)),
    layout: "horizontal",
    fit: "height",
    size: 32pt,
    gutter: 18pt,
  ),
)

#title-slide()

= Overview

== Content slide with header logo
The top-right corner logo appears only when `logo` is supplied and `logo-on` allows it.

#title-slide(
  title: [Grid Logo Variant],
  logos: (
    items: (mark([A]), mark([B]), mark([C]), mark([D])),
    layout: "grid",
    columns: 2,
    size: 26pt,
  ),
)
