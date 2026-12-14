// Shared document typography for reports, papers, memos, and letters.

#import "@preview/sci-propos-core:0.2.0": (
  defaults, resolve-accent, sp-style, resolve-fonts, lang-key, word,
)

#let doc-defaults = (
  base-size: 10.5pt,
  code-size: 9pt,
  heading-sizes: (14pt, 12pt, 10.5pt, 10.5pt),
  title-size: 19pt,
)

#let _margins(paper) = if paper == "us-letter" {
  (x: 1in, top: 1in, bottom: 1in)
} else {
  (x: 2.5cm, top: 2.5cm, bottom: 2.5cm)
}

#let doc-fonts(style, heading-style, key, font: auto, heading-font: auto, cjk-font: auto, code-font: auto, math-font: auto) = {
  let body = resolve-fonts(style, key, font: font, cjk-font: cjk-font, code-font: code-font, math-font: math-font)
  let head = resolve-fonts(heading-style, key, font: heading-font, cjk-font: if heading-style == style { cjk-font } else { auto }, code-font: code-font, math-font: math-font)
  (body: body, head: head.text)
}

#let document-setup(
  kind: "report",
  lang: "en",
  style: "serif",
  heading-style: "sans",
  paper: "a4",
  size: auto,
  justify: true,
  numbered: true,
  accent: none,
  columns: 1,
  font: auto,
  heading-font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  running-header: none,
  footer: auto,
  body,
) = {
  assert(style in ("serif", "sans"), message: kind + ": style must be \"serif\" or \"sans\"")
  assert(heading-style in ("serif", "sans"), message: kind + ": heading-style must be \"serif\" or \"sans\"")
  assert(paper in ("a4", "us-letter"), message: kind + ": paper must be \"a4\" or \"us-letter\"")
  assert(columns in (1, 2), message: kind + ": columns must be 1 or 2")

  let key = lang-key(lang)
  let cjk = key == "zh-Hans"
  let acc = resolve-accent(accent)
  let fonts = doc-fonts(
    style, heading-style, key,
    font: font, heading-font: heading-font, cjk-font: cjk-font,
    code-font: code-font, math-font: math-font,
  )
  let base = if size == auto { doc-defaults.base-size } else { size }
  let scale = base / doc-defaults.base-size

  let conf = defaults + acc + (
    lang: key,
    style: style,
    base-size: base,
    code-size: doc-defaults.code-size * scale,
    source-size: 0.85 * base,
    math-align: center,
    table-rule: 1.1pt,
    table-midrule: 0.45pt,
    doc-kind: kind,
    heading-font: fonts.head,
  )
  let hs = doc-defaults.heading-sizes.map(s => s * scale)

  let header = if running-header == none { none } else {
    context {
      if counter(page).get().first() > 1 {
        align(right, text(font: fonts.head, size: 0.82 * base, fill: conf.muted, running-header))
      }
    }
  }

  let footer = if footer == auto {
    context {
      let n = counter(page).get().first()
      let total = counter(page).final().first()
      if total > 1 {
        align(center, text(size: 0.85 * base, fill: conf.muted, number-width: "tabular", str(n)))
      }
    }
  } else { footer }

  set page(
    paper: paper,
    margin: _margins(paper),
    columns: columns,
    fill: conf.paper,
    header: header,
    footer: footer,
  )

  show: sp-style.with(conf, fonts.body, key)

  set text(size: base, hyphenate: not cjk and justify)
  set par(
    justify: justify,
    leading: if cjk { 0.82em } else { 0.62em },
    spacing: if cjk { 0.85em } else { 0.9em },
    first-line-indent: if cjk { (amount: 2em, all: true) } else { 0pt },
  )

  // Lists stay flush without paragraph indent.
  set list(marker: (text(fill: conf.muted)[•], text(fill: conf.muted)[–], text(fill: conf.muted)[·]),
    indent: 0.6em, spacing: 0.55em)
  set enum(indent: 0.6em, spacing: 0.55em)
  show list: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)

  // Headings: crisp black ink (print-safe, restrained), clear vertical hierarchy.
  set heading(numbering: if numbered { "1.1" } else { none })
  show heading: set text(font: fonts.head, weight: "bold", fill: conf.ink, hyphenate: false)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: hs.at(0))
  show heading.where(level: 2): set text(size: hs.at(1))
  show heading.where(level: 3): set text(size: hs.at(2))
  show heading: it => {
    let l = calc.min(it.level, 3) - 1
    block(
      above: (1.65em, 1.35em, 1.15em).at(l),
      below: (0.75em, 0.6em, 0.5em).at(l),
      sticky: true,
      if it.numbering == none { it.body } else {
        [#text(number-width: "tabular", counter(heading).display(it.numbering))#h(0.55em)#it.body]
      },
    )
  }

  // Figures & tables: caption below figures, above tables.
  set figure(gap: 0.7em)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: word(key, "caption-sep"))
  show figure.caption: it => {
    set par(first-line-indent: 0pt, justify: false)
    set text(size: 0.88 * base, fill: conf.secondary)
    let cap = {
      text(font: fonts.head, weight: "bold", fill: conf.ink,
        [#it.supplement#if not cjk [ ]#context it.counter.display(it.numbering)])
      it.separator
      it.body
    }
    layout(size => {
      let one-line = measure(cap).width <= size.width
      block(width: 100%, align(if one-line { center } else { left }, cap))
    })
  }
  show figure: set block(above: 1.3em, below: 1.3em)

  set math.equation(numbering: if numbered { "(1)" } else { none })

  set bibliography(title: word(key, "references"))
  show outline.entry.where(level: 1): set text(weight: "bold")
  set outline(title: word(key, "contents"), indent: auto)

  show footnote.entry: set text(size: 0.84 * base, fill: conf.muted)
  set footnote.entry(indent: 0pt, separator: line(length: 28%, stroke: 0.5pt + conf.rule))

  show table: set text(size: 0.92 * base, hyphenate: false)
  show table: set par(justify: false, first-line-indent: 0pt)

  body
}
