// Shared palette and configuration state.
//
// Default palette is pure-black minimalist on crisp white paper, paired with
// low-chroma neutral grays (adapted from Lettepa's OKLCH neutral steps) for
// clean visual layering without decorative clutter. Users may supply a single
// institutional `accent` color (e.g., `rgb("#00561F")`).

#let palette = (
  paper: rgb("#ffffff"),
  ink: rgb("#141414"),
  secondary: rgb("#47484c"),  // captions, secondary text (~9.1:1 on white)
  muted: rgb("#5e616d"),      // page numbers, footnotes, sources (~6.2:1 on white)
  subtle: rgb("#b2bbbe"),     // comparison/control chart series, subtle ticks
  rule: rgb("#c4cbcf"),       // thin structural dividers
  surface: rgb("#f5f6f7"),    // code blocks and optional subtle callouts
)

// High-contrast, restrained categorical colors for multi-series charts on white.
#let chart-colors = (
  rgb("#1661ab"),  // deep blue
  rgb("#c21f30"),  // crimson
  rgb("#806332"),  // bronze / ochre
  rgb("#1e9eb3"),  // cyan-blue
  rgb("#12aa9c"),  // teal
)

/// Resolve an optional accent color. `none` / `auto` yields pure black ink.
#let resolve-accent(accent) = {
  if accent == none or accent == auto {
    (accent: palette.ink, has-accent: false)
  } else {
    assert(type(accent) == color, message: "sci-propos: accent must be a color or none")
    (accent: accent, has-accent: true)
  }
}

#let defaults = (
  // Colors
  paper: palette.paper,
  ink: palette.ink,
  secondary: palette.secondary,
  muted: palette.muted,
  subtle: palette.subtle,
  rule: palette.rule,
  surface: palette.surface,
  accent: palette.ink,
  has-accent: false,
  // Language & style
  lang: "en",
  style: "sans",
  // Sizes (16:9 slide reference; themes override as needed)
  base-size: 19pt,
  title-size: 25pt,
  lead-size: 17pt,
  code-size: 14pt,
  code-leading: 0.55em,
  source-size: 12.5pt,
  footer-size: 12.5pt,
  qr-size: 120pt,
  // Rules
  table-rule: 1.2pt,
  table-midrule: 0.5pt,
  annotate-stroke: 0.85pt,
  math-align: center,
)

#let sp-config = state("sci-propos-config", defaults)

/// Current theme configuration (call inside `context`).
#let cfg() = sp-config.get()
