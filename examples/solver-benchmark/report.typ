// Build: typst compile report.typ
#import "@preview/sci-propos-writing:0.2.0": *
#import "figures.typ": convergence-plot, scaling-plot

#show: report.with(
  kind: [Technical Report],
  doc-id: [TR-2026-04],
  version: [v1.0],
  title: [Verification and Scaling of a Second-Order Implicit Transport Solver],
  authors: ([Ada Lovelace], [Alan Turing]),
  affiliation: [Institute of Computational Engineering],
  date: datetime(year: 2026, month: 12, day: 11),
  running-header: [TR-2026-04 · Implicit Transport Solver],
  summary: [
    We verify spatial convergence and parallel scaling for a locally
    conservative second-order finite-volume scheme paired with implicit BDF2
    time stepping and algebraic multigrid (AMG) preconditioning. Across four
    mesh refinements ($32^2$ to $256^2$), the observed convergence order is
    $2.00$, wall-clock runtime decreases by $2.3 times$ relative to explicit
    RK4 at matched $L_2$ error, and strong scaling reaches $87%$ on 4 096 cores.
  ],
  keywords: [finite volume, implicit time integration, algebraic multigrid, verification],
)

= Introduction

Stiff transport problems impose severe stability limits on explicit time
integrators whenever mesh spacing decreases near boundaries or material
interfaces. Implicit integration removes the parabolic step-size restriction
but shifts computational cost into the linear solver. This report verifies the
accuracy, conservation, and strong-scaling performance of an implicit BDF2
formulation preconditioned with Chebyshev-smoothed AMG.

= Mathematical Formulation

On a bounded domain $Omega subset bb(R)^2$, we solve the balance law

$ frac(partial u, partial t) + nabla dot bold(F)(u) = nabla dot (D nabla u) + S(bold(x), t), $ <eq:balance>

with diffusion coefficient $D > 0$ and manufactured source term $S$. Cell-wise
integration of @eq:balance using second-order interface reconstruction guarantees
exact cancellation of interior fluxes.

= Verification and Scaling Results

@fig:perf presents spatial convergence alongside parallel strong scaling up to
4 096 cores, and @tab:solvers compares linear-solver cost at $1.2 times 10^7$
degrees of freedom.

#figure(
  cols(gutter: 1.2em, align: center + horizon)[
    #convergence-plot(w: 225pt, h: 145pt, fs: 8.5pt)
  ][
    #scaling-plot(w: 225pt, h: 145pt, fs: 8.5pt)
  ],
  caption: [Spatial $L_2$ error decay (left) and strong-scaling efficiency from 256 to 4 096 cores (right).],
) <fig:perf>

#figure(
  table(
    columns: 5,
    align: (left, right, right, right, right),
    table.header([Preconditioner], [Setup (s)], [Solve (s)], [Iters], [Memory (GB)]),
    [Block Jacobi], [0.05], [14.80], [312], [1.1],
    [ILU(0)], [0.42], [6.20], [118], [1.9],
    [AMG (Chebyshev)], [0.85], [1.92], [31], [2.4],
  ),
  caption: [Linear-solver performance at 256 cores ($1.2 times 10^7$ DOFs, GMRES tolerance $10^(-10)$).],
) <tab:solvers>

= Conclusions

The second-order implicit formulation attains exact asymptotic convergence
while reducing wall-clock runtime by more than a factor of two over explicit
and ILU baselines. Extending the smoother to anisotropic three-dimensional
meshes is the primary next step.
