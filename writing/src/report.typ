// Technical reports, research preprints/papers, and appendices.

#import "@preview/sci-propos-core:0.2.0": format-date, lang-key, word, cfg, fit-logo
#import "base.typ": document-setup, doc-defaults

#let _fmt-date(key, date) = if date == auto { format-date(key, datetime.today()) } else { format-date(key, date) }

#let _people(authors, key) = if type(authors) == array {
  if key == "zh-Hans" { authors.join([、]) }
  else { authors.join([, ], last: [ and ]) }
} else { authors }

#let _summary-block(label, body, keywords: none, key: "en") = context {
  let c = cfg()
  block(width: 100%, above: 1.4em, below: 1.6em, {
    set par(first-line-indent: 0pt)
    block(below: 0.5em, text(font: c.heading-font, weight: "bold", size: 1.0em, fill: c.ink, label))
    body
    if keywords != none {
      let sep = if key == "zh-Hans" [：] else [: ]
      block(above: 0.8em, [#text(font: c.heading-font, weight: "bold", fill: c.ink, word(key, "keywords"))#sep#keywords])
    }
  })
}

/// Technical, laboratory, or engineering report.
#let report(
  title: none,
  subtitle: none,
  kind: none,
  doc-id: none,
  version: none,
  authors: none,
  affiliation: none,
  date: auto,
  logo: none,
  summary: none,
  summary-title: auto,
  keywords: none,
  toc: false,
  title-page: false,
  running-header: none,
  lang: "en",
  style: "serif",
  heading-style: "sans",
  paper: "a4",
  size: auto,
  justify: true,
  numbered: true,
  accent: none,
  font: auto,
  heading-font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  body,
) = {
  let key = lang-key(lang)
  set document(title: if type(title) == content { title } else { none })
  let rh = if running-header == auto { title } else { running-header }
  show: document-setup.with(
    kind: "report", lang: lang, style: style, heading-style: heading-style,
    paper: paper, size: size, justify: justify, numbered: numbered, accent: accent,
    running-header: rh, font: font, heading-font: heading-font, cjk-font: cjk-font,
    code-font: code-font, math-font: math-font,
  )

  context {
    let c = cfg()
    let head = c.heading-font
    let meta-parts = (kind, doc-id, version).filter(x => x != none)
    let title-block = block(width: 100%, below: if title-page { 0pt } else { 1.4em }, {
      set par(first-line-indent: 0pt, justify: false)
      set text(hyphenate: false)
      if logo != none {
        block(below: 1.2em, fit-logo(logo, height: 28pt))
      }
      if meta-parts.len() > 0 {
        block(below: 0.6em, text(
          font: head,
          size: 0.88em,
          weight: "semibold",
          fill: if c.has-accent { c.accent } else { c.muted },
          meta-parts.join(word(key, "sep")),
        ))
      }
      if title != none {
        block(below: 0.55em, text(
          font: head,
          size: doc-defaults.title-size * (c.base-size / doc-defaults.base-size),
          weight: "bold",
          fill: c.ink,
          title,
        ))
      }
      if subtitle != none {
        block(below: 0.9em, text(font: head, size: 1.15em, fill: c.secondary, subtitle))
      }
      v(0.35em)
      if authors != none { block(below: 0.3em, _people(authors, key)) }
      if affiliation != none { block(below: 0.3em, text(fill: c.secondary, affiliation)) }
      if date != none { block(below: 0pt, text(fill: c.muted, _fmt-date(key, date))) }
    })

    if title-page {
      v(1fr)
      title-block
      v(2fr)
    } else {
      title-block
    }
  }

  if title-page { pagebreak() }
  if summary != none {
    _summary-block(
      if summary-title == auto { word(key, "summary") } else { summary-title },
      summary,
      keywords: keywords,
      key: key,
    )
  }
  if toc { outline(); pagebreak(weak: true) }
  body
}

/// Research manuscript or preprint (single-column default, optional two-column).
#let paper(
  title: none,
  authors: (),
  affiliations: (),
  correspondence: none,
  date: none,
  abstract: none,
  keywords: none,
  columns: 1,
  running-header: none,
  lang: "en",
  style: "serif",
  heading-style: "sans",
  paper: "a4",
  size: auto,
  justify: true,
  numbered: true,
  accent: none,
  font: auto,
  heading-font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  body,
) = {
  let key = lang-key(lang)
  set document(title: if type(title) == content { title } else { none })
  let rh = if running-header == auto { title } else { running-header }
  show: document-setup.with(
    kind: "paper", lang: lang, style: style, heading-style: heading-style,
    paper: paper, size: size, justify: justify, numbered: numbered, accent: accent,
    columns: columns, running-header: rh, font: font, heading-font: heading-font,
    cjk-font: cjk-font, code-font: code-font, math-font: math-font,
  )

  let top-block = context {
    let c = cfg()
    block(width: 100%, below: 0.8em, {
      set par(first-line-indent: 0pt, justify: false)
      set text(hyphenate: false)
      if title != none {
        block(below: 0.85em, text(
          font: c.heading-font,
          size: 17pt * (c.base-size / doc-defaults.base-size),
          weight: "bold",
          fill: c.ink,
          title,
        ))
      }
      if authors.len() > 0 { block(below: 0.55em, authors.join([, ])) }
      set text(size: 0.9em, fill: c.secondary)
      for (i, a) in affiliations.enumerate() {
        block(above: 0.2em, below: 0.2em, [#super[#(i + 1)]#a])
      }
      if correspondence != none { block(above: 0.45em, text(fill: c.muted, correspondence)) }
      if date != none { block(above: 0.35em, text(fill: c.muted, _fmt-date(key, date))) }
    })
    if abstract != none {
      _summary-block(word(key, "abstract"), abstract, keywords: keywords, key: key)
    }
  }

  if columns == 2 {
    place(top, scope: "parent", float: true, top-block)
  } else {
    top-block
  }
  body
}

/// Appendices: `#show: appendix` starts each top-level heading on a new page as
/// "Appendix A: Title" ("附录 A　标题") and numbers figures/tables/equations A-1, (A-1).
#let appendix(body) = {
  counter(heading).update(0)
  let letter(n) = numbering("A", n)
  let prefix() = letter(counter(heading).get().first())
  set heading(supplement: context word(cfg().lang, "appendix"), numbering: (..n) => {
    let n = n.pos()
    if n.len() == 1 { letter(n.first()) } else { numbering("A.1", ..n) }
  })
  show heading.where(level: 1): it => {
    if it.numbering == none { return it }
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)
    counter(math.equation).update(0)
    context {
      let c = cfg()
      let key = c.lang
      block(
        above: 0pt,
        below: 1em,
        sticky: true,
        text(
          font: c.heading-font,
          weight: "bold",
          fill: c.ink,
          size: doc-defaults.heading-sizes.at(0) * (c.base-size / doc-defaults.base-size),
          [#word(key, "appendix") #counter(heading).display(it.numbering)#if key == "zh-Hans" [　] else [: ]#it.body],
        ),
      )
    }
  }
  set figure(numbering: n => context [#prefix()-#n])
  set math.equation(numbering: n => context [(#prefix()-#n)])
  body
}
