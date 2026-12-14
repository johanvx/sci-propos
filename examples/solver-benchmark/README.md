# Example: Solver Verification & Scaling Suite

A cohesive, neutral example showing all components of `sci-propos` working
together with pure-black minimalist typography (and optional single
institutional accent color):

- `figures.typ` — high-data-ink-ratio vector plots with direct curve labels
- `talk.typ` — concise research talk (`sci-propos-presentation`)
- `talk.pptx` — PowerPoint deck built directly from `powerpoint/presentation-sans.potx` (`build_talk_pptx.py`)
- `report.typ` — technical verification report (`sci-propos-writing`)
- `poster.typ` — A0 conference poster reusing the same vector figures (`sci-propos-poster`)

## Building

After running `./scripts/install-local.sh` from the repository root:

```sh
cd examples/solver-benchmark
typst compile talk.typ
typst compile --input accent=00561F talk.typ talk-accent.pdf
typst compile --input handout=notes talk.typ talk-handout.pdf
typst compile report.typ
typst compile poster.typ
uv run --with python-pptx python build_talk_pptx.py
```
