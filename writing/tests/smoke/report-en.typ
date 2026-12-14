#import "../../lib.typ": *

#show: report.with(
  kind: [Technical Report],
  doc-id: [TR-2026-04],
  version: [v1.0],
  title: [Verification of a Second-Order Implicit Transport Solver],
  authors: ([Ada Lovelace], [Alan Turing]),
  affiliation: [Department of Computational Engineering, Institute of Technology],
  date: datetime(year: 2026, month: 12, day: 11),
  running-header: [TR-2026-04 · Implicit Transport Solver Verification],
  summary: [
    We evaluate a second-order finite-volume scheme with implicit BDF2 time
    integration on a manufactured benchmark problem. Across four mesh levels
    ($32^2$ to $256^2$), the observed spatial convergence rate is $2.00$ and
    runtime decreases by $2.1 times$ relative to an explicit fourth-order
    baseline at matched $L_2$ error ($1.0 times 10^(-3)$).
  ],
  keywords: [finite volume, implicit time integration, convergence verification],
)

= Introduction

Accurate verification of numerical discretizations requires isolating spatial
and temporal truncation errors on problems with known analytical solutions.
This report documents grid convergence, linear-solver scaling, and discrete
conservation for the proposed implicit solver.

= Governing Equations

The scalar balance law on a bounded domain $Omega subset bb(R)^2$ is written as

$ frac(partial u, partial t) + nabla dot bold(F)(u) = nabla dot (D nabla u) + S(bold(x), t), $ <eq:balance>

where $D > 0$ denotes the diffusion coefficient and $S$ is the manufactured
source term. @eq:balance is integrated over each cell $Omega_i$ using
second-order midpoint quadrature and BDF2 time stepping.

#callout(title: [Discrete conservation])[
  Summing cell residuals over all $Omega_i subset Omega$ cancels interior
  interface fluxes identically to machine precision ($< 10^(-15)$).
]

= Convergence Results

@tab:conv summarizes the measured $L_2$ error, observed convergence order, and
wall-clock runtime across four uniformly refined grids.

#figure(
  table(
    columns: 5,
    align: (left, right, right, right, right),
    table.header([Mesh], [DOFs], [$L_2$ Error], [Order], [Time (s)]),
    [$32 times 32$], [1 024], [$4.12 times 10^(-3)$], [—], [0.18],
    [$64 times 64$], [4 096], [$1.04 times 10^(-3)$], [1.99], [0.49],
    [$128 times 128$], [16 384], [$2.61 times 10^(-4)$], [2.00], [1.85],
    [$256 times 256$], [65 536], [$6.53 times 10^(-5)$], [2.00], [7.34],
  ),
  caption: [Grid convergence and runtime on the two-dimensional manufactured benchmark.],
) <tab:conv>

= Conclusions

The discretization attains full second-order accuracy while halving runtime
compared with the explicit baseline. Future work extends the preconditioner to
three-dimensional unstructured meshes.

#show: appendix

= Reference Parameters

All runs used IEEE-754 double precision with GMRES relative tolerance $10^(-10)$.
