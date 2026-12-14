// sci-propos-presentation: minimalist, high-signal slides for scientific and
// engineering talks, built on Touying.

#import "@preview/touying:0.8.0": *
#import "@preview/sci-propos-core:0.2.0": (
  palette, chart-colors, hl, callout, source,
  small, tiny, large, compact, vfill, hfill, citet, citep, inst,
  cols, remaining, scale-to-fit, annotate, fit-logo, qr-code,
)
#import "src/theme.typ": presentation-theme
#import "src/lead.typ": lead
#import "src/citations.typ": footcite
#import "src/slides.typ": (
  slide, title-slide, outline-slide, section-slide,
  empty-slide, focus-slide, closing-slide, bibliography-slide,
  section-label, compose,
)
#import "src/outline.typ": propos-outline
