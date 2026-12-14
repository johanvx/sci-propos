// Clean Swiss-grid scientific poster.
//
// No mandatory colored summary banners, no placeholder boxes, no visual clutter.
// Supports both classic structured posters and conclusion-headed posters.

#import "@preview/sci-propos-core:0.2.0": (
  defaults, resolve-accent, sp-style, resolve-fonts, lang-key, word, cfg, fit-logo, qr-code,
)

#let sizes = (
  "a0": (width: 841mm, height: 1189mm, columns: 2),
  "a0-landscape": (width: 1189mm, height: 841mm, columns: 3),
  "a1": (width: 594mm, height: 841mm, columns: 2),
  "48x36": (width: 48in, height: 36in, columns: 3),
  "36x48": (width: 36in, height: 48in, columns: 2),
  "16:9": (width: 48in, height: 27in, columns: 4),
)

// Type ladder on A0 (scaled by sqrt(area / A0_area) for other sizes).
#let ladder = (
  title: 78pt,
  authors: 34pt,
  affiliation: 27pt,
  heading: 40pt,
  subheading: 32pt,
  body: 28pt,
  caption: 23pt,
  small: 20pt,
)

#let _scale(page) = calc.sqrt((page.width / 1mm) * (page.height / 1mm) / (841 * 1189))

#let _render-logos(logos, h) = {
  if logos == none { return none }
  if type(logos) == array {
    grid(
      columns: (auto,) * logos.len(),
      column-gutter: h * 0.45,
      align: right + horizon,
      ..logos.map(it => fit-logo(it, height: h)),
    )
  } else {
    fit-logo(logos, height: h)
  }
}

/// Minimalist scientific and engineering poster.
#let poster(
  title: none,
  authors: none,
  affiliation: none,
  logos: none,
  summary: none,
  size: "a0",
  columns: auto,
  keep-sections: true,
  header-rule: auto,
  // Optional bottom band (omitted when all fields are `none`).
  qr: none,
  qr-caption: auto,
  contact: none,
  references: none,
  acknowledgments: none,
  // Look.
  lang: "en",
  style: "sans",
  accent: none,
  scale: auto,
  font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  body,
) = {
  assert(type(size) == dictionary or size in sizes,
    message: "poster: size must be one of " + sizes.keys().join(", ") + ", or (width:, height:)")
  let pg = if type(size) == dictionary { (columns: 2) + size } else { sizes.at(size) }
  let key = lang-key(lang)
  let cjk = key == "zh-Hans"
  let acc = resolve-accent(accent)
  let s = if scale == auto { _scale(pg) } else { scale }
  let z = ladder.pairs().map(((k, v)) => (k, v * s)).to-dict()
  let fonts = resolve-fonts(style, key, font: font, cjk-font: cjk-font, code-font: code-font, math-font: math-font)
  let ncols = if columns == auto { pg.columns } else { columns }
  let margin = 38mm * s
  let gutter = 28mm * s

  let conf = defaults + acc + (
    lang: key,
    style: style,
    base-size: z.body,
    code-size: z.body * 0.8,
    source-size: z.small,
    qr-size: 62mm * s,
    annotate-stroke: 2.2pt * s,
    table-rule: 2.6pt * s,
    table-midrule: 0.9pt * s,
  )

  set document(title: if type(title) == content { title } else { none })

  // One-page guard: only visible if content spills onto page 2+.
  let overflow-flag = context if counter(page).get().first() > 1 {
    place(
      top + left,
      dx: margin,
      dy: margin * 0.2,
      box(
        fill: rgb("#c21f30"),
        inset: 10pt * s,
        text(size: z.caption, fill: white, weight: "bold",
          [Poster exceeds one page: trim text or scale figures.]),
      ),
    )
  }

  set page(
    width: pg.width,
    height: pg.height,
    margin: margin,
    columns: ncols,
    fill: conf.paper,
    foreground: overflow-flag,
  )

  show: sp-style.with(conf, fonts, key)
  set text(size: z.body, hyphenate: false)
  set par(
    leading: if cjk { 0.72em } else { 0.56em },
    spacing: 0.85em,
    justify: false,
    first-line-indent: 0pt,
  )

  set heading(numbering: none)
  show heading: set text(hyphenate: false)
  show heading.where(level: 1): it => block(
    above: 0pt,
    below: 0.55em,
    sticky: true,
    text(size: z.heading, weight: "bold", fill: conf.accent, it.body),
  )
  show heading.where(level: 2): it => block(
    above: 0.9em,
    below: 0.35em,
    sticky: true,
    text(size: z.subheading, weight: "bold", fill: conf.ink, it.body),
  )

  set figure(numbering: none, gap: 0.45em)
  show figure.caption: set text(size: z.caption, fill: conf.secondary)
  show figure.caption: set par(justify: false)
  show figure: set block(above: 0.75em, below: 0.95em)
  show figure.where(kind: table): set figure.caption(position: top)

  // Header band.
  let header-text = {
    if title != none {
      block(below: 0.38 * z.title, text(
        size: z.title,
        weight: "bold",
        fill: conf.ink,
        hyphenate: false,
        par(leading: 0.3em, title),
      ))
    }
    if authors != none {
      block(below: 0.25 * z.authors, text(size: z.authors, weight: "semibold", fill: conf.ink, authors))
    }
    if affiliation != none {
      block(below: 0pt, text(size: z.affiliation, fill: conf.secondary, affiliation))
    }
  }

  let title-band = {
    if logos != none {
      grid(
        columns: (1fr, auto),
        column-gutter: gutter,
        align: (left + top, right + top),
        header-text,
        _render-logos(logos, 34mm * s),
      )
    } else {
      header-text
    }
    if summary != none {
      v(gutter * 0.65)
      block(
        width: 100%,
        fill: conf.surface,
        stroke: (left: 2.5pt * s + conf.accent),
        inset: (x: margin * 0.45, y: margin * 0.35),
        text(size: z.subheading, fill: conf.ink, summary),
      )
    }
    let show-rule = if header-rule == auto { summary == none } else { header-rule }
    if show-rule {
      v(gutter * 0.65)
      line(length: 100%, stroke: 1.2pt * s + conf.rule)
    }
  }

  // Optional compact footer band.
  let foot = {
    set text(size: z.small, fill: conf.secondary)
    let label(it) = block(below: 0.28em, text(weight: "bold", fill: conf.ink, it))
    let cells = ()
    let widths = ()
    if qr != none or contact != none {
      cells.push(grid(
        columns: (auto, auto),
        column-gutter: gutter * 0.6,
        align: horizon,
        if qr != none { qr-code(qr, caption: none) },
        {
          if qr != none and qr-caption != none {
            block(below: 0.45em, text(
              size: z.caption,
              weight: "semibold",
              fill: conf.accent,
              if qr-caption == auto { qr.replace(regex("^https?://"), "").trim("/", at: end) } else { qr-caption },
            ))
          }
          if contact != none { label(word(key, "contact")); contact }
        },
      ))
      widths.push(auto)
    }
    if references != none or acknowledgments != none {
      cells.push({
        if references != none { label(word(key, "references")); references }
        if acknowledgments != none {
          if references != none { v(0.55em) }
          label(word(key, "acknowledgments"))
          acknowledgments
        }
      })
      widths.push(1fr)
    }
    if cells.len() > 0 {
      line(length: 100%, stroke: 1.0pt * s + conf.rule)
      v(0.75em)
      grid(columns: widths, column-gutter: gutter * 1.2, align: left + horizon, ..cells)
    }
  }

  set std.columns(gutter: gutter)
  place(top, float: true, scope: "parent", clearance: gutter * 0.9, title-band)
  if qr != none or contact != none or references != none or acknowledgments != none {
    place(bottom, float: true, scope: "parent", clearance: gutter * 0.9, foot)
  }

  if keep-sections and body.has("children") {
    let groups = ((),)
    for child in body.children {
      if child.func() == heading and child.depth == 1 { groups.push((child,)) }
      else if child.func() == colbreak { groups.push((child,)); groups.push(()) }
      else { groups.last().push(child) }
    }
    for g in groups {
      if g.len() == 1 and g.first().func() == colbreak {
        g.first()
      } else if g.filter(c => c.func() not in (parbreak, linebreak) and c != [ ]).len() > 0 {
        let sec = g.join()
        block(width: 100%, above: 0pt, below: z.heading * 0.95, layout(size => {
          let h = measure(block(width: size.width, sec)).height
          block(breakable: h > size.height, width: 100%, above: 0pt, below: 0pt, sec)
        }))
      }
    }
  } else {
    body
  }
}
