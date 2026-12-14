#import "../../lib.typ": *

#show: poster.with(
  size: sys.inputs.at("size", default: "a0"),
  lang: sys.inputs.at("lang", default: "en"),
  accent: if sys.inputs.at("accent", default: "none") == "green" { rgb("#00561F") } else { none },
  title: [Second-Order Implicit Transport Solver Halves Runtime at Matched Accuracy],
  authors: [Ada Lovelace#inst(1), Alan Turing#inst(2)],
  affiliation: [#inst(1)Institute of Technology · #inst(2)Center for High-Performance Computing],
  summary: [Locally conservative finite-volume discretization with AMG-preconditioned BDF2 achieves exact order $2.00$ and a $2.4 times$ speedup at 256 cores.],
  contact: [Ada Lovelace · ada\@inst.edu],
  references: [[1] Doe & Smith, *J. Comput. Eng.* 48, 112–128 (2024).],
  acknowledgments: [Computing resources provided by the National HPC Center.],
)

= 1. Motivation

Explicit time integration is severely step-size restricted on stiff transport
meshes, wasting compute cycles well below the spatial accuracy threshold.

#figure(
  rect(width: 100%, height: 170mm, fill: palette.surface, stroke: 1pt + palette.rule,
    align(center + horizon, text(fill: palette.muted)[Mesh and stiffness regime diagram])),
  caption: [Computational domain with refined boundary layer.],
)

= 2. Method

$ frac(partial u, partial t) + nabla dot bold(F)(u) = nabla dot (D nabla u) + S $

- Second-order cell-centered finite-volume reconstruction.
- Implicit BDF2 integration with Chebyshev-smoothed AMG preconditioning.

#colbreak()

= 3. Verification and Scaling

#figure(
  rect(width: 100%, height: 220mm, fill: palette.surface, stroke: 1pt + palette.rule,
    align(center + horizon, text(fill: palette.muted)[Convergence and strong-scaling curves])),
  caption: [Second-order error decay (left) and 87% strong scaling to 4 096 cores (right).],
)

#figure(
  table(
    columns: 4,
    align: (left, right, right, right),
    table.header([Method], [Steps], [$L_2$ Error], [Time (s)]),
    [Explicit RK4], [6 400], [$9.0 times 10^(-4)$], [3.2],
    [Implicit BDF2 + ILU], [3 200], [$9.5 times 10^(-4)$], [2.4],
    [Implicit BDF2 + AMG], [3 200], [$9.5 times 10^(-4)$], [1.4],
  ),
  caption: [Benchmark comparison on the $128^2$ grid.],
)

= 4. Conclusions

- Full second-order accuracy confirmed across four grid refinements.
- AMG preconditioning cuts total time-to-solution by more than $2 times$ relative to explicit and ILU baselines.
