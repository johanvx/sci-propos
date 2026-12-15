# sci-propos for PowerPoint

Minimalist PowerPoint templates (`.potx`) for scientific and engineering
presentations and posters, matching `sci-propos-presentation` and
`sci-propos-poster`. Pure-black typography on white paper by default, with an
optional single institutional `accent` color (for example `--accent 00561F`).

## Presentations

- `presentation-sans.potx` — Arial + DengXian (Office-native, no installation needed)
- `presentation-serif.potx` — Georgia + SimSun (Office-native)

Double-click either file to start a new presentation. It opens with **one clean
title slide** and **8 essential layouts** — no tutorial slides to delete, no
title underline rules, and no `[Logo]` boxes cluttering every slide:

1. `Title` — centered title, optional subtitle, author / institution / date
2. `Title Split` — left-aligned metadata with a right-hand picture slot
3. `Section` — clean section number and large section title
4. `Content` — single crisp title over a full content area (text, chart, table, or image)
5. `Content with Subtitle` — title, concise takeaway line, and content area
6. `Two Columns` — balanced side-by-side columns for comparisons or figure + text
7. `Title Only` — title with a completely open canvas for complex multi-panel visuals
8. `Blank` — empty white canvas

### Theme details

- **Three-zone layout**: content and titles stay pure ink (`#141414`) on white; the bottom-right navigation placeholder (`x=492..912 pt`) stays muted gray (`#5E616D`) with room for a section label + `n / N`; the bottom-left identity zone (`x=48..468 pt`) holds either regular-weight institution/group text via *Insert › Header & Footer › Footer* (tinted when `--accent` is passed) or an independent second logo pasted on the Slide Master.
- **Chart palette**: native PowerPoint Theme Colors use crisp ink (or your institutional accent) for Series 1, muted neutral gray `#B2BBBE` for comparison Series 2, and high-contrast muted academic colors (`#1661AB`, `#C21F30`, `#806332`, `#1E9EB3`) for additional series.
- **Running logos**: content slide titles reserve `120 pt` on the top-right (`--logo-reserve 120`, pass `0` for full width) so a top-right institutional logo pasted on the Slide Master (*View › Slide Master*) never collides with long titles. A separate group/lab logo can be placed independently in the bottom-left identity zone.

## Posters

Clean Swiss-grid poster templates in `posters/` (A0 portrait, 48 × 36 in
landscape, and 16:9 e-poster, each in sans and serif). Slides are sized at
actual print dimensions so point sizes equal printed sizes.

## Rebuilding or customizing with an institutional color

Built in pure Python with `python-pptx` (no Node.js required):

```sh
cd powerpoint/source
uv run --with python-pptx python make_template.py ../presentation-sans.potx
uv run --with python-pptx python make_template.py --style serif ../presentation-serif.potx

# Institutional single-color variant (tints theme accent1 + bottom-left identity footer; titles stay pure ink):
uv run --with python-pptx python make_template.py --accent 00561F ../presentation-custom.potx

# Posters (a0, 48x36, 16:9):
uv run --with python-pptx python make_poster.py a0 ../posters/poster-a0-sans.potx
uv run --with python-pptx python make_poster.py 48x36 ../posters/poster-48x36-sans.potx
uv run --with python-pptx python make_poster.py 16:9 ../posters/poster-16x9-sans.potx

# Validate structure and geometry:
python3 validate.py ../presentation-sans.potx ../presentation-serif.potx
```
