// Shared typography rules applied once by each theme (slides, documents, posters).
//
// Design principles:
// - Pure black ink for body, strong, and emphasis (never flood prose with color).
// - High data-ink ratio: three-line booktabs tables with tabular numerals,
//   restrained neutral code blocks, quiet list markers and block quotes.

#import "config.typ": sp-config
#import "strings.typ": text-lang

#let sp-style(conf, fonts, key, body) = {
  set text(font: fonts.text, size: conf.base-size, fill: conf.ink, ..text-lang(key))
  set par(leading: 0.62em, spacing: 0.95em, justify: false)
  show math.equation: set text(font: fonts.math)
  show math.equation.where(block: true): set align(conf.at("math-align", default: center))

  // Lists: quiet neutral markers, tabular numerals so lists never jitter.
  set list(marker: (text(fill: conf.muted)[•], text(fill: conf.muted)[–], text(fill: conf.muted)[·]),
    spacing: 0.65em, indent: 0.3em)
  set enum(spacing: 0.65em, indent: 0.3em)
  set terms(spacing: 0.65em)
  show enum: set text(number-width: "tabular")
  show list: it => { set list(spacing: 0.45em); it }
  show enum: it => { set enum(spacing: 0.45em); it }

  // Strong & emphasis stay crisp ink. Chinese avoids synthetic italics.
  show strong: set text(weight: "bold")
  show emph: it => if fonts.cjk { text(weight: "semibold", it.body) } else { text(style: "italic", it.body) }

  // Links: institutional accent if enabled, subtle muted underline in pure-black mode.
  show link: it => if conf.has-accent {
    text(fill: conf.accent, it)
  } else {
    underline(stroke: 0.45pt + conf.muted, offset: 2pt, it)
  }

  // Native code blocks work directly without wrapper helpers.
  show raw: set text(font: fonts.code)
  show raw.where(block: false): set text(size: 0.92em)
  show raw.where(block: true): it => block(
    width: 100%,
    fill: conf.surface,
    inset: (x: 0.85em, y: 0.65em),
    radius: 2pt,
    {
      set par(leading: conf.code-leading, spacing: 0pt, justify: false, first-line-indent: 0pt)
      set text(size: conf.code-size, fill: conf.ink)
      it
    },
  )

  // Tables: booktabs three-line style with tabular figures and repeating headers.
  set table(stroke: none, inset: (x: 0.7em, y: 0.45em))
  show table: it => {
    if it.has("label") and it.label == <sp-table> {
      it
    } else {
      let top-rule = conf.at("table-rule", default: 1.2pt) + conf.ink
      let mid-rule = conf.at("table-midrule", default: 0.5pt) + conf.secondary
      set text(number-width: "tabular")
      [#table(
        columns: it.columns,
        align: it.align,
        inset: it.inset,
        stroke: none,
        fill: it.fill,
        table.hline(y: 0, stroke: top-rule),
        table.hline(y: 1, stroke: mid-rule),
        ..it.children,
        table.hline(stroke: top-rule),
      )<sp-table>]
    }
  }
  show table.cell.where(y: 0): set text(weight: "bold")

  // Block quotes: subtle neutral hairline, no loud color bar.
  show quote.where(block: true): it => block(
    width: 100%,
    stroke: (left: 1.5pt + conf.rule),
    inset: (left: 1em, y: 0.25em),
    {
      set par(first-line-indent: 0pt)
      it.body
      if it.attribution != none {
        block(above: 0.45em, text(size: 0.85em, fill: conf.secondary)[— #it.attribution])
      }
    },
  )

  show figure.caption: set text(size: 0.84em, fill: conf.secondary)
  show footnote.entry: set text(size: 0.68em, fill: conf.muted)

  sp-config.update(conf)
  body
}
