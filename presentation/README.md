# sci-propos-presentation

Minimalist, high-signal slides for scientific and engineering talks on
[Touying](https://touying-typ.github.io). Pure-black typography on white paper
by default, with an optional single institutional `accent` color (for example
`accent: rgb("#00561F")`). Supports English (`en`) and Simplified Chinese
(`zh-Hans`).

## Quick start

```typst
#import "@preview/sci-propos-presentation:0.2.0": *

#show: presentation-theme.with(
  title: [Talk Title],
  author: [Author Name],
  institution: [Institution],
  date: datetime.today(),
  // accent: rgb("#00561F"),
  // logo: image("logo.svg"),
)

#title-slide()
#outline-slide()

= Results

== Second-order scheme halves runtime at equal accuracy
#image("convergence.svg", height: 260pt)

#closing-slide(title: [Summary], contact: [author\@institution.edu])[
  - Key finding one
  - Key finding two
]
```

Compile directly with `typst compile main.typ`. No wrapper scripts or
font-detection command lines are needed.

## Theme options

| Option | Default | Notes |
|---|---|---|
| `aspect-ratio` | `"16-9"` | `"16-9"` or `"4-3"` |
| `lang` | `"en"` | `"en"` or `"zh-Hans"` |
| `style` | `"sans"` | `"sans"` or `"serif"` |
| `accent` | `none` | Pure black (`#141414`) by default, or any single `color` |
| `font`, `cjk-font`, `code-font`, `math-font` | `auto` | Override any font role |
| `base-size`, `title-size`, `lead-size`, `code-size` | `19pt`, `auto` | Global type scale |
| `math-align` | `center` | `center` or `left` |
| `slide-level` | `2` | `2` (`= Section`, `== Slide`) or `3` (adds subsections) |
| `section-slides` | `true` | `false` skips automatic section divider slides |
| `outline-style` | `"parts"` | `"parts"` or `"thesis"` (subsections + slide numbers) |
| `numbering` | `(section: true, subsection: true, title: false)` | Toggle section, subsection, and slide-title numbering |
| `section-label` | `"footer"` | `"footer"`, `"top"`, or `none` |
| `title-rule` | `false` | Optional thin rule below slide titles |
| `content-align` | `horizon` | `horizon` or `top` |
| `count-title` | `true` | Count the title page (number hidden) |
| `logo` | `none` | Optional top-right header/title logo (`image("logo.svg")`); omitted when `none` |
| `title-logos` | `auto` | Reuses `logo`, or accepts content, an array, or `(items:, layout:, fit:, size:, columns:, gutter:)` |
| `logo-on` | `"title-only"` | `"title-only"`, `"content"`, `"all"`, or `none` |
| `footer-left` | `none` | Optional bottom-left identity text or independent logo (`auto` reuses `institution`, oversized logos auto-fit to `16pt`) |
| `footer-left-color` | `"muted"` | `"muted"` (default gray), `"accent"`, or any Typst `color` (e.g. `rgb("#00561F")`) |
| `handout` | `auto` | `true`, `"notes"`, `false`, or `--input handout=notes` |

## Slides and helpers

- `title-slide(image:, logos:, align:, ...)` — centered by default, optional `image:` split layout.
- `outline-slide()` — section overview in `"parts"` or `"thesis"` style.
- `== Title` or `slide(title:, align:, text-size:, ...)[...]` — content slide; optional `#lead[...]` sits beneath the title.
- `focus-slide[...]` — dark-background emphasis slide.
- `closing-slide(title:, lead:, contact:, qr:)[...]` — summary/conclusion slide, or a minimal thank-you page when called without a title/body.
- `bibliography-slide(bib: read("refs.bib"))` and `#show: appendix` (backup slides excluded from total).
- Helpers from `sci-propos-core`: `cols`, `hl`, `callout`, `source`, `annotate`, `remaining`, `scale-to-fit`, `qr-code`, `footcite`, `inst`, `compact`.

## License

Code: MIT (`LICENSE`). Starter files in `template/`: MIT-0 (`LICENSE-MIT-0`).
