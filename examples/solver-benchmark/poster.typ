// Build: typst compile poster.typ
#import "@preview/sci-propos-poster:0.2.0": *
#import "figures.typ": convergence-plot, runtime-bars, scaling-plot

#show: poster.with(
  size: "a0",
  title: [Second-Order Implicit Transport Solver Halves Runtime and Scales to 4 096 Cores],
  authors: [Ada Lovelace#inst(1), Alan Turing#inst(2)],
  affiliation: [#inst(1)Institute of Computational Engineering · #inst(2)National HPC Center],
  summary: [Locally conservative finite-volume BDF2 with AMG preconditioning attains exact order 2.00, cuts runtime by 2.3×, and holds 87% strong scaling at 4 096 cores.],
  contact: [Ada Lovelace · ada.lovelace\@ice.edu],
  references: [[1] Doe & Smith, _J. Comput. Eng._ 48, 112–128 (2024).],
  acknowledgments: [Computing allocation provided by the National HPC Center.],
)

= 1. Motivation

Explicit time integration wastes compute cycles on stiff meshes where the
stability time step falls orders of magnitude below the accuracy threshold.

= 2. Formulation

$ frac(partial u, partial t) + nabla dot bold(F)(u) = nabla dot (D nabla u) + S(bold(x), t) $

- Locally conservative cell-centered second-order finite-volume fluxes.
- Implicit BDF2 time stepping with GMRES + Chebyshev-smoothed AMG.

= 3. Spatial Accuracy

#figure(
  align(center, convergence-plot(w: 365mm, h: 215mm, fs: 24pt)),
  caption: [Measured $L_2$ error across four grid refinements ($32^2$ to $256^2$).],
)

#colbreak()

= 4. Runtime & Parallel Scaling

#figure(
  align(center, runtime-bars(w: 365mm, h: 145mm, fs: 25pt)),
  caption: [Wall-clock runtime at matched $L_2$ error ($1.0 times 10^(-3)$).],
)

#figure(
  align(center, scaling-plot(w: 365mm, h: 215mm, fs: 24pt)),
  caption: [Strong-scaling efficiency from 256 to 4 096 cores ($1.2 times 10^7$ DOFs).],
)

= 5. Conclusions

- Asymptotic order $p = 2.00$ verified with machine-precision flux conservation.
- AMG preconditioning keeps iteration counts flat at scale (31 vs. 118 for ILU).
