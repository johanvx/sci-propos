// Clean outline renderers: "parts" (default) and "thesis" (with subsections and slide numbers).

#import "@preview/sci-propos-core:0.2.0": cfg
#import "sections.typ": sections, section-number, subsection-number

#let _parts(secs, current, c, name-size, gap) = {
  let numbered = c.numbering.section
  let cells = ()
  for s in secs {
    let active = current == none or current == s.number
    let color = if active { c.accent } else { c.subtle }
    let weight = if active { "bold" } else { "regular" }
    if numbered {
      cells.push(text(size: name-size, weight: weight, fill: color, number-width: "tabular", section-number(s.number)))
    }
    cells.push(block(above: 0pt, below: 0pt, text(size: name-size, weight: weight, fill: color, s.body)))
  }
  grid(
    columns: if numbered { (auto, 1fr) } else { (1fr,) },
    column-gutter: 0.65em,
    row-gutter: gap,
    align: left + top,
    ..cells,
  )
}

#let _thesis(secs, current, c, sec-size, sub-size, gap) = {
  let leaders = box(width: 1fr, text(fill: c.rule, repeat(gap: 0.35em)[.]))
  let cells = ()
  for s in secs {
    let active = current == none or current == s.number
    let color = if active { c.accent } else { c.muted }
    let weight = if active { "bold" } else { "regular" }
    let sub-color = if active { c.secondary } else { c.subtle }
    cells.push(if c.numbering.section {
      text(size: sec-size, weight: weight, fill: color, number-width: "tabular", str(s.number))
    } else { [] })
    cells.push(text(size: sec-size, weight: weight, fill: color)[#s.body #leaders #text(number-width: "tabular")[#s.slide]])
    for sub in s.subs {
      let sn = subsection-number(s.number, sub.number)
      cells.push(none)
      cells.push(text(size: sub-size, fill: sub-color)[#if sn != none [#box(width: 2.3em, text(number-width: "tabular", sn))]#sub.body #leaders #text(number-width: "tabular")[#sub.slide]])
    }
  }
  grid(
    columns: (if c.numbering.section { 1.8em } else { 0pt }, 1fr),
    row-gutter: gap,
    align: left + bottom,
    ..cells,
  )
}

#let propos-outline(current: none, style: auto) = context {
  let c = cfg()
  let st = if style == auto { c.outline-style } else { style }
  let secs = sections()
  if secs.len() == 0 { return none }
  if st == "parts" {
    _parts(secs, current, c, 1.25em, 0.9em)
  } else if st == "thesis" {
    _thesis(secs, current, c, 1.05em, 0.88em, 0.55em)
  } else {
    panic("sci-propos: outline-style must be \"parts\" or \"thesis\", got " + repr(st))
  }
}
