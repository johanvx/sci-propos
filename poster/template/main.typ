// Sizes: "a0" (2 cols), "a0-landscape" (3), "a1" (2), "48x36" (3), "36x48" (2), "16:9" (4).
// Build: typst compile main.typ
#import "@preview/sci-propos-poster:0.2.0": *

#show: poster.with(
  size: "a0",
  title: [Poster Title: State the Core Finding or Subject Clearly],
  authors: [First Author#inst(1), Second Author#inst(2)],
  affiliation: [#inst(1)Department, Institution · #inst(2)Laboratory, City],
  // accent: rgb("#00561F"), // optional institutional single color (default: pure black)
  // logos: image("logo.svg"),
  summary: [Optional one-sentence takeaway or core quantitative finding.],
  contact: [First Author · author\@institution.edu],
  references: [[1] Author et al., *Journal*, 2026.],
)

= 1. Motivation

Brief problem statement (two to three concise sentences). Keep figures and
quantitative evidence at full column width.

#figure(
  rect(width: 100%, height: 180mm, fill: palette.surface, stroke: 0.8pt + palette.rule,
    align(center + horizon, text(fill: palette.muted)[Figure 1])),
  caption: [Concise caption noting axes, units, and the main trend.],
)

= 2. Method

$ frac(partial u, partial t) + nabla dot bold(F)(u) = S(u) $

- Key modeling assumption or discretization step.
- Verification against reference benchmark.

#colbreak()

= 3. Key Results

#figure(
  rect(width: 100%, height: 240mm, fill: palette.surface, stroke: 0.8pt + palette.rule,
    align(center + horizon, text(fill: palette.muted)[Primary quantitative evidence])),
  caption: [Comparison of accuracy and runtime across benchmark cases.],
)

#table(
  columns: 4,
  align: (left, right, right, right),
  table.header([Method], [DOFs], [$L_2$ Error], [Time (s)]),
  [Baseline], [16 384], [$1.2 times 10^(-3)$], [4.1],
  [Proposed], [16 384], [$2.6 times 10^(-4)$], [1.9],
)

= 4. Conclusions

- Primary quantitative takeaway.
- Practical implication and next step.
