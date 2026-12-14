# sci-propos-poster

Clean Swiss-grid posters for scientific and engineering conferences, in English
(`en`) and Simplified Chinese (`zh-Hans`). Pure-black typography on white paper
by default, with an optional single institutional `accent` color (for example
`accent: rgb("#00561F")`).

## Quick start

```typst
#import "@preview/sci-propos-poster:0.2.0": *

#show: poster.with(
  size: "a0",
  title: [Second-Order Conservative Solver Halves Runtime at Fixed Accuracy],
  authors: [First Author#inst(1), Second Author#inst(2)],
  affiliation: [#inst(1)Department, Institution · #inst(2)Laboratory],
  // accent: rgb("#00561F"),
  // logos: image("logo.svg"),
  contact: [author\@institution.edu],
)

= 1. Motivation
...
```

## Options

| Option | Default | Notes |
|---|---|---|
| `size` | `"a0"` | `"a0"` (2 cols), `"a0-landscape"` (3), `"a1"` (2), `"48x36"` (3), `"36x48"` (2), `"16:9"` (4), or `(width:, height:, columns:)` |
| `columns` | `auto` | Override default column count |
| `title`, `authors`, `affiliation`, `logos` | `none` | Header metadata; logos are omitted unless provided |
| `summary` | `none` | Optional concise takeaway band under the header |
| `header-rule` | `true` | Thin structural rule separating header from columns |
| `keep-sections` | `true` | Prevent a level-1 section from splitting across columns |
| `qr`, `qr-caption`, `contact`, `references`, `acknowledgments` | `none` | Optional bottom band (omitted when all are `none`) |
| `lang` | `"en"` | `"en"` or `"zh-Hans"` |
| `style` | `"sans"` | `"sans"` or `"serif"` |
| `accent` | `none` | Pure black (`#141414`) by default, or any single `color` |
| `scale` | `auto` | Automatic area-based scaling relative to A0 |
| `font`, `cjk-font`, `code-font`, `math-font` | `auto` | Override individual font roles |

## License

Code: MIT (`LICENSE`). Starter files in `template/`: MIT-0 (`LICENSE-MIT-0`).
