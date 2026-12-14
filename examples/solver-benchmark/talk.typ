// Build: typst compile talk.typ
// Institutional accent variant: typst compile --input accent=00561F talk.typ talk-accent.pdf
// Notes handout: typst compile --input handout=notes talk.typ talk-handout.pdf
#import "@preview/sci-propos-presentation:0.2.0": *
#import "figures.typ": convergence-plot, runtime-bars, scaling-plot

#let accent-hex = sys.inputs.at("accent", default: "")
#let accent-color = if accent-hex == "" { none } else { rgb("#" + accent-hex) }
#let plot-accent = if accent-color == none { palette.ink } else { accent-color }

#show: presentation-theme.with(
  title: [Second-Order Implicit Transport Solver],
  author: [Ada Lovelace and Alan Turing],
  institution: [Institute of Computational Engineering],
  date: datetime(year: 2026, month: 12, day: 11),
  accent: accent-color,
  section-slides: false,
)

#title-slide()
#speaker-note[Open by stating the bottleneck: explicit time steps shrink quadratically with mesh refinement on stiff multi-scale domains.]

#outline-slide()

= Formulation

== Governing equation and discrete conservation

#cols(ratios: (1.25fr, 1fr), align: left + horizon)[
  $ frac(partial u, partial t) + nabla dot bold(F)(u) = nabla dot (D nabla u) + S(bold(x), t) $

  #callout(title: [Conservation property])[
    Interface fluxes cancel identically across interior faces ($< 10^(-15)$),
    independent of time step size.
  ]
][
  - Second-order cell-centered finite volume
  - Implicit BDF2 time integration
  - GMRES with Chebyshev-smoothed AMG#footnote[Doe & Smith, _J. Comput. Eng._ 48, 112–128 (2024).]
]
#speaker-note[Point to the conservation property: moving to an implicit scheme does not sacrifice local flux balance.]

= Verification

== Spatial accuracy and runtime at matched error

#cols(ratios: (1.15fr, 1fr), align: center + horizon)[
  #convergence-plot(accent: plot-accent, w: 365pt, h: 215pt, fs: 11.5pt)
][
  #runtime-bars(accent: plot-accent, w: 350pt, h: 150pt, fs: 12.5pt)
]
#speaker-note[Placing convergence and runtime side by side lets the audience verify both order of accuracy (p = 2.00) and the 2.3x wall-clock reduction without flipping slides.]

= Parallel Scaling

== AMG maintains 87% strong scaling to 4 096 cores

#cols(ratios: (1.2fr, 1fr), align: left + horizon)[
  #align(center, scaling-plot(accent: plot-accent, w: 390pt, h: 225pt, fs: 12pt))
][
  #table(
    columns: 3,
    align: (left, right, right),
    table.header([Solver], [Iters], [Solve (s)]),
    [Block Jacobi], [312], [14.80],
    [ILU(0)], [118], [6.20],
    [AMG], [31], [1.92],
  )
  #source[256-core reference ($1.2 times 10^7$ DOFs).]
]
#speaker-note[Iteration count stays nearly flat as core count increases, whereas ILU(0) degrades as subdomains shrink.]

#closing-slide(title: [Summary], contact: [ada.lovelace\@ice.edu])[
  - Second-order accuracy ($p = 2.00$) verified across four grid levels ($32^2$ to $256^2$).
  - Wall-clock runtime cut by $2.3 times$ relative to explicit RK4 at matched $L_2$ error.
  - Strong-scaling efficiency remains $87%$ at 4 096 cores with AMG preconditioning.
]
#speaker-note[Leave this slide visible during questions.]

#show: appendix

== Backup: solver tolerances and hardware
- IEEE-754 double precision; relative GMRES residual $10^(-10)$.
- Dual-socket 64-core nodes connected via InfiniBand HDR.
