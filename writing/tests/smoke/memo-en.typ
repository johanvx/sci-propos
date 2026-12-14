#import "../../lib.typ": *

#show: memo.with(
  to: [Simulation Architecture Group],
  from: [Solver Performance Team],
  date: datetime(year: 2026, month: 12, day: 11),
  subject: [Preconditioner selection for 3D unstructured implicit solves],
  doc-id: [MEMO-2026-18],
  note: [Internal Review Brief],
)

= Decision Summary

Adopt algebraic multigrid (AMG) with Chebyshev smoothers as the default
preconditioner for problems above $10^6$ degrees of freedom. Compared with
ILU(0), AMG reduces GMRES iterations by $3.8 times$ and total wall time by
$2.4 times$ on 256 cores.

= Quantitative Comparison

#table(
  columns: 5,
  align: (left, right, right, right, right),
  table.header([Preconditioner], [Setup (s)], [Solve (s)], [Iters], [Memory (GB)]),
  [Block Jacobi], [0.05], [14.80], [312], [1.1],
  [ILU(0)], [0.42], [6.20], [118], [1.9],
  [AMG (Chebyshev)], [0.85], [1.92], [31], [2.4],
)

= Action Items

1. Enable AMG as default when global unknowns exceed $10^6$.
2. Retain ILU(0) fallback for small single-node test cases where setup cost dominates.
