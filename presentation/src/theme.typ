// Presentation theme entry point.

#import "@preview/touying:0.8.0": *
#import "@preview/sci-propos-core:0.2.0": (
  defaults, resolve-accent, sp-style, lang-key, resolve-fonts, reject-unknown,
)
#import "slides.typ": slide, section-slide

// Notes region for `handout: "notes"` (slide above, speaker notes below).
#let _handout-notes(self: none, note: none, slide-preview: none) = {
  let m = self.store.margin-x
  block(width: 100%, height: 100%, inset: (x: m, top: 20pt, bottom: 30pt), fill: defaults.paper, {
    set align(left + top)
    set text(fill: defaults.ink, weight: "regular", size: 16pt)
    set par(leading: 0.65em, spacing: 0.85em)
    line(length: 100%, stroke: 0.5pt + defaults.rule)
    v(12pt)
    if note != none { note }
  })
}

/// Minimalist presentation theme for scientific and engineering talks.
///
/// ```typst
/// #show: presentation-theme.with(
///   title: [Talk Title],
///   author: [Author Name],
///   institution: [Institution],
///   date: datetime.today(),
/// )
/// ```
///
/// - aspect-ratio (str): "16-9" (default) or "4-3".
/// - lang (str): "en" or "zh-Hans".
/// - style (str): "sans" (default) or "serif".
/// - accent (color, none): `none` for pure-black minimalist, or a single
///   institutional color (e.g., `rgb("#00561F")`).
/// - font, cjk-font, code-font, math-font (str, array, auto): override font roles.
/// - math-align (alignment): `center` (default) or `left`.
/// - base-size, title-size, lead-size, code-size (length, auto): typography scale.
/// - slide-level (int): 2 (`= Section`, `== Slide`) or 3 (`== Subsection`, `=== Slide`).
/// - section-slides (bool): auto-insert a clean section divider at every `= Section`.
/// - outline-style (str): "parts" (default) or "thesis" (with subsections and slide numbers).
/// - numbering (dictionary): `(section: true, subsection: true, title: false)`.
/// - section-label (str, none): "footer" (default), "top", or `none`.
/// - title-rule (bool): optional hairline under slide titles (default `false`).
/// - content-align (alignment): default slide body alignment (`horizon` or `top`).
/// - count-title (bool): count the title slide (number hidden; outline is slide 2).
/// - logo (content, none): optional header/title logo (`none` by default).
/// - title-logos (content, array, dictionary, auto, none): independent title-page logo group.
/// - logo-on (str, none): "title-only" (default), "content", "all", or `none`.
/// - footer-left (content, str, auto, none): optional bottom-left identity text or
///   independent logo (`none` by default; `auto` reuses `institution`).
/// - footer-left-color (str, color): `"muted"` (default), `"accent"`, or any `color`.
/// - handout (bool, str, auto): `false`, `true`, `"notes"`, or `auto` (`--input handout=...`).
/// - title, subtitle, author, institution, date, extra: optional shorthand metadata
///   (Touying `config-info(...)` also works and takes precedence if passed).
#let presentation-theme(
  aspect-ratio: "16-9",
  lang: "en",
  style: "sans",
  accent: none,
  font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  math-align: center,
  base-size: defaults.base-size,
  title-size: auto,
  lead-size: auto,
  code-size: auto,
  slide-level: 2,
  section-slides: true,
  outline-style: "parts",
  numbering: (section: true, subsection: true, title: false),
  section-label: "footer",
  title-rule: false,
  content-align: horizon,
  count-title: true,
  logo: none,
  title-logos: auto,
  logo-on: "title-only",
  footer-left: none,
  footer-left-color: "muted",
  handout: auto,
  title: none,
  subtitle: none,
  author: none,
  institution: none,
  date: none,
  extra: none,
  ..args,
  body,
) = {
  reject-unknown(args, (), "presentation-theme")
  assert(slide-level in (2, 3), message: "presentation-theme: slide-level must be 2 or 3")
  assert(outline-style in ("parts", "thesis"),
    message: "presentation-theme: outline-style must be \"parts\" or \"thesis\"")
  assert(section-label in ("footer", "top", none),
    message: "presentation-theme: section-label must be \"footer\", \"top\" or none")
  assert(logo-on in ("title-only", "content", "all", none),
    message: "presentation-theme: logo-on must be \"title-only\", \"content\", \"all\" or none")
  assert(footer-left == none or footer-left == auto or type(footer-left) in (content, str),
    message: "presentation-theme: footer-left must be content, str, auto or none")
  assert(footer-left-color in ("muted", "accent") or type(footer-left-color) == color,
    message: "presentation-theme: footer-left-color must be \"muted\", \"accent\" or a color")
  assert(math-align in (left, center, right),
    message: "presentation-theme: math-align must be left, center or right")
  assert(type(numbering) == dictionary and numbering.keys().all(k => k in ("section", "subsection", "title")),
    message: "presentation-theme: numbering takes (section:, subsection:, title:)")

  let key = lang-key(lang)
  let fonts = resolve-fonts(style, key, font: font, cjk-font: cjk-font, code-font: code-font, math-font: math-font)
  let acc = resolve-accent(accent)
  let scale = base-size / defaults.base-size

  let margin-x = 42pt
  let margin-top = 66pt
  let margin-top-label = 84pt
  let margin-bottom = 32pt
  let header-ascent = 14pt

  let conf = defaults + acc + (
    lang: key,
    style: style,
    math-align: math-align,
    base-size: base-size,
    title-size: if title-size == auto { defaults.title-size * scale } else { title-size },
    lead-size: if lead-size == auto { defaults.lead-size * scale } else { lead-size },
    code-size: if code-size == auto { defaults.code-size * scale } else { code-size },
    table-rule: 1.5pt * scale,
    table-midrule: 0.55pt * scale,
    margin-x: margin-x,
    margin-top: margin-top,
    margin-top-label: margin-top-label,
    margin-bottom: margin-bottom,
    header-ascent: header-ascent,
    logo-height: 22pt,
    footer-logo-height: 16pt,
    slide-level: slide-level,
    outline-style: outline-style,
    numbering: (section: true, subsection: true, title: false) + numbering,
    section-label: section-label,
    title-rule: title-rule,
    content-align: content-align,
    logo: logo,
    title-logos: title-logos,
    logo-on: logo-on,
    footer-left: footer-left,
    footer-left-color: footer-left-color,
  )

  let handout = if handout == auto { sys.inputs.at("handout", default: "false") } else { handout }
  let notes-handout = handout == "notes"
  let plain-handout = handout == true or handout == "true"

  let info-args = (:)
  if title != none { info-args.insert("title", title) }
  if subtitle != none { info-args.insert("subtitle", subtitle) }
  if author != none { info-args.insert("author", author) }
  if institution != none { info-args.insert("institution", institution) }
  if date != none { info-args.insert("date", date) }
  if extra != none { info-args.insert("extra", extra) }

  show: touying-slides.with(
    config-info(..info-args),
    config-page(
      ..utils.page-args-from-aspect-ratio(aspect-ratio),
      fill: conf.paper,
      margin: (
        x: margin-x,
        top: if section-label == "top" { margin-top-label } else { margin-top },
        bottom: margin-bottom,
      ),
      header-ascent: header-ascent,
      footer-descent: 10pt,
    ),
    config-common(
      slide-fn: slide,
      new-section-slide-fn: if section-slides { section-slide } else { none },
      receive-body-for-new-section-slide-fn: true,
      slide-level: slide-level,
      zero-margin-header: false,
      zero-margin-footer: false,
      handout: plain-handout or notes-handout,
      show-notes-on-second-screen: if notes-handout { bottom } else { none },
      notes-fn: if notes-handout { _handout-notes } else { touying-notes },
    ),
    config-colors(primary: conf.accent),
    config-store(
      accent: conf.accent,
      has-accent: conf.has-accent,
      section-label: section-label,
      logo-on: logo-on,
      count-title: count-title,
      content-align: content-align,
      margin-x: margin-x,
      margin-top: margin-top,
      margin-top-label: margin-top-label,
      margin-bottom: margin-bottom,
    ),
    config-methods(init: (self: none, body) => {
      show heading: set text(size: 1em, fill: conf.accent)
      set footnote(numbering: "1")
      set footnote.entry(
        indent: 0pt,
        gap: 0.35em,
        separator: line(length: 140pt, stroke: 0.5pt + conf.rule),
      )
      sp-style(conf, fonts, key, body)
    }),
    ..args.pos(),
  )
  body
}
