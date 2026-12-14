// High-density engineering memorandum / technical brief (Tufte-inspired).

#import "@preview/sci-propos-core:0.2.0": format-date, lang-key, word, cfg, fit-logo
#import "base.typ": document-setup

/// Compact technical memorandum or review brief.
#let memo(
  to: none,
  from: none,
  cc: none,
  date: auto,
  subject: none,
  doc-id: none,
  logo: none,
  note: none,
  lang: "en",
  style: "serif",
  heading-style: "sans",
  paper: "a4",
  size: auto,
  justify: true,
  numbered: false,
  accent: none,
  font: auto,
  heading-font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  body,
) = {
  let key = lang-key(lang)
  set document(title: if type(subject) == content { subject } else { none })
  let footer = context {
    let c = cfg()
    let n = counter(page).get().first()
    let total = counter(page).final().first()
    set text(size: 0.84 * c.base-size, fill: c.muted, number-width: "tabular")
    grid(columns: (1fr, auto), if note != none { note }, if total > 1 [#n / #total])
  }
  show: document-setup.with(
    kind: "memo", lang: lang, style: style, heading-style: heading-style,
    paper: paper, size: size, justify: justify, numbered: numbered, accent: accent,
    footer: footer, font: font, heading-font: heading-font, cjk-font: cjk-font,
    code-font: code-font, math-font: math-font,
  )

  context {
    let c = cfg()
    let lab(name) = text(font: c.heading-font, weight: "bold", fill: c.secondary, word(key, name))
    let rows = ()
    if to != none { rows += (lab("to"), to) }
    if from != none { rows += (lab("from"), from) }
    if cc != none { rows += (lab("cc"), cc) }
    rows += (lab("date"), if date == auto { format-date(key, datetime.today()) } else { format-date(key, date) })
    if subject != none { rows += (lab("subject"), text(weight: "bold", fill: c.ink, subject)) }

    block(width: 100%, below: 1.4em, {
      set par(first-line-indent: 0pt, justify: false)
      if logo != none or doc-id != none {
        grid(
          columns: (1fr, auto),
          align: (left + horizon, right + horizon),
          if logo != none { fit-logo(logo, height: 24pt) },
          if doc-id != none { text(font: c.heading-font, size: 0.88em, fill: c.muted, doc-id) },
        )
        v(0.8em)
      }
      grid(
        columns: (auto, 1fr),
        column-gutter: 1.2em,
        row-gutter: 0.55em,
        align: (right, left),
        ..rows,
      )
      v(0.75em)
      line(length: 100%, stroke: 0.6pt + c.ink)
    })
  }
  body
}
