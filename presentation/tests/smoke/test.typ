#import "../../lib.typ": *

#show: presentation-theme.with(
  title: [Minimalist Presentation Smoke Test],
  author: [Ada Lovelace],
  institution: [Institute for Computational Science],
  date: datetime(year: 2026, month: 12, day: 11),
)

#title-slide()
#outline-slide()

= Formulation

== Governing equations
#lead[Pure-black default typography maximizes visual contrast and breathing room]

#cols(ratios: (1.2fr, 1fr), align: left + horizon)[
  $ frac(partial phi, partial t) + nabla dot (bold(v) phi) = nabla dot (D nabla phi) + S $

  #callout(title: [Conservation])[
    Discrete flux balance holds to machine precision on every control volume.
  ]
][
  - Structured or unstructured grids
  - Second-order spatial reconstruction
  - Implicit BDF2 time integration#footnote[J. Doe, *Numerical Methods*, 2024.]
]

= Verification

== Benchmark convergence

#align(center, table(
  columns: 4,
  align: (left, right, right, right),
  table.header([Mesh], [DOFs], [$L_2$ Error], [Order]),
  [$32 times 32$], [1 024], [$4.12 times 10^(-3)$], [—],
  [$64 times 64$], [4 096], [$1.04 times 10^(-3)$], [1.99],
  [$128 times 128$], [16 384], [$2.61 times 10^(-4)$], [2.00],
))
#align(center, source[Manufactured solution test, double precision.])

== Code integration

```python
def residual(u, rhs, dt):
    return (u - rhs) / dt + operator(u)
```

#closing-slide(title: [Summary], contact: [ada\@ics.edu])[
  - Observed order of accuracy matches theoretical second order ($p = 2.00$).
  - Pure-black typography leaves maximum room for quantitative evidence.
]

#show: appendix

== Backup: iteration counts
Backup slides remain numbered without changing the total in the footer.
