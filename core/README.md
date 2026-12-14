# sci-propos-core

Shared minimalist palette, cross-platform fonts, typography rules, and layout
primitives for `sci-propos-presentation`, `sci-propos-writing`, and
`sci-propos-poster`. Most documents import one of those three packages directly.

## Palette

Pure-black ink on white paper by default, paired with low-chroma neutral grays
for clean layering without decorative clutter. Any package accepts an optional
single institutional `accent` color (for example `accent: rgb("#00561F")`).

| Token | Hex | Role |
|---|---|---|
| `paper` | `#ffffff` | Page background |
| `ink` | `#141414` | Body text, strong, emphasis, default headings |
| `secondary` | `#47484c` | Captions, secondary labels (9.1:1 on white) |
| `muted` | `#5e616d` | Page numbers, footnotes, sources, list markers (6.2:1) |
| `subtle` | `#b2bbbe` | Comparison chart series, inactive ticks |
| `rule` | `#c4cbcf` | Thin structural dividers |
| `surface` | `#f5f6f7` | Code blocks and understated callouts |

## Exported helpers

- `cols(..bodies, ratios:, gutter:, align:)`: two- or multi-column grids and small multiples.
- `hl[...]`: explicit accent highlight (bold ink in pure-black mode).
- `callout(title:)[...]`: quiet emphasis block for key equations, theorems, or findings.
- `source[...]`: unobtrusive source line under a figure or table.
- `annotate(figure, (x:, y:, dx:, dy:, label:), ..)`: direct call-out labels on diagrams.
- `remaining(size => ...)`, `scale-to-fit(...)`: responsive slide sizing.
- `fit-logo(item, height:, width:)`: uniform aspect-preserving logo scaling.
- `qr-code(url, size:, caption:)`: lazy-loaded QR code (`tiaoma` 0.3).
- `inst(..n)`, `citet`, `citep`, `small`, `tiny`, `large`, `compact`, `vfill`, `hfill`.

Requires Typst 0.15 or newer.

## License

MIT
