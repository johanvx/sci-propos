# sci-propos-writing

Minimalist Typst templates for scientific and engineering documents: technical
reports (`report`), research manuscripts/preprints (`paper`), high-density
engineering memoranda (`memo`), and formal correspondence / journal cover
letters (`letter`).

Pure-black typography on white paper by default, with an optional single
institutional `accent` color (for example `accent: rgb("#00561F")`). Supports
English (`en`) and Simplified Chinese (`zh-Hans`).

## Quick start

```typst
#import "@preview/sci-propos-writing:0.2.0": *

#show: report.with(
  kind: [Technical Report],
  doc-id: [TR-2026-01],
  title: [Verification of a Second-Order Solver],
  authors: ([Author One], [Author Two]),
  affiliation: [Department, Institution],
  summary: [Concise summary with key quantitative outcomes.],
)

= Introduction
...
```

## Common options

| Option | Default | Notes |
|---|---|---|
| `lang` | `"en"` | `"en"` or `"zh-Hans"` |
| `style` | `"serif"` | Body style: `"serif"` (Libertinus Serif) or `"sans"` |
| `heading-style` | `"sans"` | Heading style: `"sans"` or `"serif"` |
| `paper` | `"a4"` | `"a4"` (2.5 cm margins) or `"us-letter"` (1 in margins) |
| `size` | `10.5pt` | Base body size |
| `justify` | `true` | Justified with hyphenation in English |
| `numbered` | `true` | Numbered headings (`1.1`) and equations `(1)` (`false` by default in `memo` and `letter`) |
| `accent` | `none` | Pure black by default, or any single `color` |
| `font`, `heading-font`, `cjk-font`, `code-font`, `math-font` | `auto` | Override individual font roles |

## Document types

- **`report`**: `kind`, `doc-id`, `version`, `title`, `subtitle`, `authors`, `affiliation`, `date`, `logo`, `summary`, `keywords`, `toc`, `title-page`, `running-header`.
- **`paper`**: `title`, `authors` (`([Ada#inst(1)], ...)`), `affiliations`, `correspondence`, `date`, `abstract`, `keywords`, `columns: 1 | 2`, `running-header`.
- **`memo`**: compact technical brief (`to`, `from`, `cc`, `date`, `subject`, `doc-id`, `logo`, `note`).
- **`letter`**: clean modern block style for journal cover letters and formal correspondence (`sender`, `recipient`, `date`, `subject`, `salutation`, `closing`, `signature`, `signature-image`, `enclosures`, `cc`, `logo`).
- **`appendix`**: `#show: appendix` starts each section on a new page (`Appendix A: ...` / `附录 A　...`) and numbers figures, tables, and equations as `A-1` and `(A-1)`.

## License

Code: MIT (`LICENSE`). Starter files in `template/`: MIT-0 (`LICENSE-MIT-0`).
