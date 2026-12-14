#import "../../lib.typ": *

#show: paper.with(
  title: [Second-Order Conservative Implicit Discretization for Stiff Transport],
  authors: ([Ada Lovelace#inst(1)], [Alan Turing#inst(1, 2)]),
  affiliations: (
    [Department of Computational Engineering, Institute of Technology],
    [Center for High-Performance Computing],
  ),
  correspondence: [Corresponding author: ada.lovelace\@inst.edu],
  abstract: [
    We formulate a locally conservative second-order finite-volume scheme for
    stiff multi-scale transport systems. Numerical experiments confirm
    asymptotic second-order convergence and a $2.4 times$ speedup over standard
    ILU-preconditioned baselines at 256 cores.
  ],
  keywords: [finite volume, implicit solver, algebraic multigrid],
)

= Introduction

Efficient simulation of stiff transport phenomena requires both discrete
conservation and scalable linear solvers.

= Formulation

Consider the balance law

$ frac(partial u, partial t) + nabla dot bold(F)(u) = S(u). $ <eq:paper>

Discretizing @eq:paper in space and time yields a sparse nonsymmetric linear
system solved at each step by preconditioned GMRES.
