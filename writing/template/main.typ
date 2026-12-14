// Build: typst compile main.typ
// Other document types (`paper`, `memo`, `letter`): see the package README.
#import "@preview/sci-propos-writing:0.2.0": *

#show: report.with(
  kind: [Technical Report],
  doc-id: [TR-2026-01],
  title: [Report Title],
  authors: ([Author One], [Author Two]),
  affiliation: [Department, Institution],
  date: datetime.today(),
  lang: "en",              // "en" or "zh-Hans"
  paper: "a4",             // "a4" or "us-letter"
  // accent: rgb("#00561F"), // optional single institutional color (default: pure black)
  summary: [Concise summary of scope, method, quantitative results, and conclusions.],
)

= Introduction

State the objective, scope, and context of the work.

= Method

Describe the governing equations, setup, and numerical or experimental procedure:

$ frac(partial u, partial t) + nabla dot bold(F)(u) = S(u) $ <eq:model>

= Results

Summarize the key quantitative findings in @tab:summary.

#figure(
  table(
    columns: 4,
    align: (left, right, right, right),
    table.header([Case], [DOFs], [$L_2$ Error], [Time (s)]),
    [Coarse], [1 024], [$4.12 times 10^(-3)$], [0.4],
    [Fine], [16 384], [$2.61 times 10^(-4)$], [1.9],
  ),
  caption: [Mesh convergence summary for the reference benchmark.],
) <tab:summary>

= Conclusions

Summarize whether each objective was met and note any limitations.

#show: appendix

= Supplementary Data

Additional derivations or raw tables go here.
