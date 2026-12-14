# sci-propos

Minimalist Typst packages and native PowerPoint / Word templates for
scientific and engineering communication: presentations, technical reports,
preprints, memoranda, academic cover letters, and conference posters.

Designed for **pure human authoring** with zero decorative clutter:

- **Pure-black ink on white paper by default**, layered with low-chroma neutral
  grays for high data-ink ratio and crisp printing.
- **Optional single institutional accent color** (for example
  `accent: rgb("#00561F")` in Typst or `--accent 00561F` in PowerPoint/Word),
  applied sparingly to structural anchors rather than flooding body text or
  drawing tinted cards.
- **Zero-boilerplate Typst**: compile directly with `typst compile main.typ`;
  no wrapper scripts, no placeholder `[Logo]` boxes, no font-detection shell
  pipelines.
- **Clean Office templates**: PowerPoint `.potx` files open to a single blank
  title slide backed by 8 essential layouts; Word `.dotx` files include true
  automatic multi-level heading numbering, a centered/numbered Equation style,
  and booktabs three-line tables.
- **Languages**: English (`en`) and Simplified Chinese (`zh-Hans`).

## Components

| Folder | Package / Output | Description |
|---|---|---|
| `core/` | `sci-propos-core` 0.2.0 | Shared minimalist palette, fonts, typography rules, and layout primitives |
| `presentation/` | `sci-propos-presentation` 0.2.0 | High-signal slides on Touying (`sans` default, `serif` optional) |
| `writing/` | `sci-propos-writing` 0.2.0 | Technical reports (`report`), preprints (`paper`), engineering briefs (`memo`), and cover letters (`letter`) |
| `poster/` | `sci-propos-poster` 0.2.0 | Clean Swiss-grid posters (`a0`, `a0-landscape`, `a1`, `48x36`, `36x48`, `16:9`) |
| `powerpoint/` | `presentation-{sans,serif}.potx`, `posters/*.potx` | Pure-Python generated PowerPoint templates with 8 essential layouts |
| `word/` | `report-en.dotx`, `report-en-letter.dotx`, `report-zh.dotx` | Pure-Python generated Word report templates with auto multi-level numbering |
| `examples/` | `solver-benchmark/` | End-to-end example sharing one vector figure set across slides, PowerPoint, report, and poster |

## Installing Typst packages locally

Until the `0.2.0` packages are published to Typst Universe, run the included
symlink script once from the repository root (macOS / Linux):

```sh
./scripts/install-local.sh
```

Then compile any template or example directly:

```sh
typst compile examples/solver-benchmark/talk.typ
typst compile --input accent=00561F examples/solver-benchmark/talk.typ talk-accent.pdf
typst compile examples/solver-benchmark/report.typ
typst compile examples/solver-benchmark/poster.typ
```

On Windows, copy or symlink `core/`, `presentation/`, `writing/`, and `poster/`
to `%APPDATA%\typst\packages\preview\sci-propos-<name>\0.2.0\`.

## Rebuilding Office templates

Both PowerPoint and Word templates are generated in pure Python using `uv` (no
Node.js required):

```sh
# PowerPoint presentations & posters
uv run --with python-pptx python powerpoint/source/make_template.py powerpoint/presentation-sans.potx
uv run --with python-pptx python powerpoint/source/make_template.py --style serif powerpoint/presentation-serif.potx
uv run --with python-pptx python powerpoint/source/make_poster.py a0 powerpoint/posters/poster-a0-sans.potx

# Word reports (English A4 / US Letter, Simplified Chinese A4)
uv run --with python-docx python word/source/make_template.py word/report-en.dotx
uv run --with python-docx python word/source/make_template.py --paper us-letter word/report-en-letter.dotx
uv run --with python-docx python word/source/make_template.py --lang zh-Hans word/report-zh.dotx
```

Add `--accent 00561F` (any 6-digit hex color) to generate an institutional
single-color variant.

## License

MIT (`LICENSE`). Starter files under each package's `template/` directory are
MIT-0 (`LICENSE-MIT-0`), so documents created from them require no attribution.
