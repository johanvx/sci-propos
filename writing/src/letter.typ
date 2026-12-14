// Formal correspondence and academic journal cover letters.
//
// - English ("en"): clean modern block style (flush left), standard for journal
//   cover letters, reference letters, and engineering correspondence.
// - Simplified Chinese ("zh-Hans"): standard Chinese formal letter layout.

#import "@preview/sci-propos-core:0.2.0": format-date, lang-key, word, cfg, fit-logo
#import "base.typ": document-setup

#let letter(
  sender: none,
  recipient: none,
  date: auto,
  subject: none,
  salutation: none,
  closing: auto,
  signature: none,
  signature-image: none,
  enclosures: none,
  cc: none,
  logo: none,
  lang: "en",
  style: "serif",
  heading-style: "sans",
  paper: "a4",
  size: auto,
  justify: true,
  accent: none,
  font: auto,
  heading-font: auto,
  cjk-font: auto,
  code-font: auto,
  math-font: auto,
  body,
) = {
  let key = lang-key(lang)
  show: document-setup.with(
    kind: "letter", lang: lang, style: style, heading-style: heading-style,
    paper: paper, size: size, justify: justify, numbered: false, accent: accent,
    font: font, heading-font: heading-font, cjk-font: cjk-font,
    code-font: code-font, math-font: math-font,
  )

  let the-date = if date == auto { format-date(key, datetime.today()) } else { format-date(key, date) }
  let closing = if closing == auto { word(key, "closing") } else { closing }
  let plain(it) = { set par(first-line-indent: 0pt, justify: false); it }
  let sign-space = if signature-image != none {
    block(above: 0.45em, below: 0.45em, signature-image)
  } else {
    v(2.8em)
  }

  if key == "en" {
    context {
      let c = cfg()
      if logo != none or sender != none {
        plain(grid(
          columns: (1fr, auto),
          align: (left + top, right + top),
          if sender != none { text(size: 0.92em, fill: c.secondary, sender) },
          if logo != none { fit-logo(logo, height: 28pt) },
        ))
        v(1.6em)
      }
      if the-date != none { plain(text(fill: c.secondary, the-date)); v(1.4em) }
      if recipient != none { plain(recipient); v(1.3em) }
      if subject != none {
        plain(block(below: 1.2em, text(font: c.heading-font, weight: "bold", fill: c.ink, subject)))
      }
      if salutation != none { plain(block(below: 1.0em, salutation)) }
    }
    body
    v(1.2em)
    plain({
      if closing != none { closing }
      sign-space
      if signature != none { signature }
    })
    if enclosures != none or cc != none {
      v(1.4em)
      context {
        set text(size: 0.92em, fill: cfg().secondary)
        if enclosures != none { plain[#word(key, "enclosure"): #enclosures] }
        if cc != none { plain[#word(key, "cc"): #cc] }
      }
    }
  } else {
    // Simplified Chinese formal letter.
    context {
      let c = cfg()
      if logo != none { plain(block(below: 1em, fit-logo(logo, height: 26pt))) }
      if subject != none {
        plain(align(center, block(below: 1.4em, text(font: c.heading-font, size: 1.35em, weight: "bold", fill: c.ink, subject))))
      }
    }
    if salutation != none { plain(block(below: 0.6em, salutation)) }
    body
    if closing != none {
      let (a, b) = if type(closing) == array { closing } else { (closing, none) }
      parbreak()
      a
      if b != none { plain(block(above: 0.7em, b)) }
    }
    v(1.4em)
    plain(align(right, block(align(left, {
      sign-space
      if signature != none { signature }
      if the-date != none { linebreak(); the-date }
    }))))
    if sender != none {
      v(0.7em)
      context plain(align(right, block(align(left, text(size: 0.9em, fill: cfg().secondary, sender)))))
    }
    if enclosures != none or cc != none {
      v(1.2em)
      context {
        set text(size: 0.92em, fill: cfg().secondary)
        if enclosures != none { plain[#word(key, "enclosure")：#enclosures] }
        if cc != none { plain[#word(key, "cc")：#cc] }
      }
    }
  }
}
