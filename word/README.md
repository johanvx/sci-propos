# sci-propos for Word

Minimalist Word report templates (`.dotx`) matching `sci-propos-writing`, built
with Office-native fonts (no font installation required) and pure-black
typography by default.

| File | Paper | Language |
|---|---|---|
| `report-en.dotx` | A4 | English |
| `report-en-letter.dotx` | US Letter | English |
| `report-zh.dotx` | A4 | Simplified Chinese (2-char indent, CJK spacing) |

Double-click a `.dotx` file to start a new report with:

- **Automatic multi-level heading numbering** (`1`, `1.1`, `1.1.1`) bound to `Heading 1–3` (works with Word's automatic Table of Contents).
- **Equation** style with centered and right-aligned tab stops (`Tab`, equation, `Tab`, `(1)`).
- **Three-Line Table** style with repeating header rows across page breaks.
- **Clean first page** (`different first page` header/footer: running title and page numbers begin on page 2).
- **Minimal skeleton**: ready to overwrite immediately without clearing pages of instructional placeholders.

## Rebuilding or setting an institutional accent

```sh
cd word/source
uv run --with python-docx python make_template.py ../report-en.dotx
uv run --with python-docx python make_template.py --paper us-letter ../report-en-letter.dotx
uv run --with python-docx python make_template.py --lang zh-Hans ../report-zh.dotx

# Optional institutional single-color accent:
uv run --with python-docx python make_template.py --accent 00561F ../report-en-accent.dotx
```
