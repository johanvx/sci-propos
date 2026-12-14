// Zero-configuration cross-platform font fallback stacks.
// Typst bundles Libertinus Serif, New Computer Modern Math, and DejaVu Sans Mono.
// Users may override any role directly with `font:`, `cjk-font:`, `code-font:`, or `math-font:`.

#let candidates = (
  sans: ("Inter", "Noto Sans", "Helvetica Neue", "Arial"),
  serif: ("Libertinus Serif",),
  mono: ("Noto Sans Mono", "DejaVu Sans Mono"),
  math: ("New Computer Modern Math",),
  cjk: (
    sans: ("Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei"),
    serif: ("Noto Serif SC", "Noto Serif CJK SC", "Songti SC", "SimSun"),
  ),
)

#let _as-list(val, fallback) = {
  if val == auto { fallback }
  else if type(val) == array { val }
  else { (val,) }
}

/// Resolve font families for `style` ("sans" or "serif") and normalized `key` ("en" or "zh-Hans").
#let resolve-fonts(style, key, font: auto, cjk-font: auto, code-font: auto, math-font: auto) = {
  assert(style in ("sans", "serif"),
    message: "sci-propos: style must be \"sans\" or \"serif\", got " + repr(style))
  let latin = _as-list(font, candidates.at(style))
  let is-cjk = key == "zh-Hans"
  let cjk = if is-cjk { _as-list(cjk-font, candidates.cjk.at(style)) } else { () }
  let text-font = if is-cjk {
    latin.map(f => (name: f, covers: "latin-in-cjk")) + cjk
  } else {
    latin
  }
  let mono = _as-list(code-font, candidates.mono)
  (
    text: text-font,
    code: if is-cjk { mono + cjk } else { mono },
    math: _as-list(math-font, candidates.math),
    cjk: is-cjk,
  )
}
