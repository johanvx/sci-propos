// Section tree query for outline slides, section dividers, and footer locators.

#import "@preview/touying:0.8.0": utils
#import "@preview/sci-propos-core:0.2.0": cfg

#let _before(a, b) = a.page() < b.page() or (a.page() == b.page() and a.position().y <= b.position().y)

#let sections() = {
  let c = cfg()
  let h1 = query(heading.where(level: 1)).filter(h => h.outlined)
  let h2 = if c.slide-level >= 3 { query(heading.where(level: 2)).filter(h => h.outlined) } else { () }
  let slide-no(loc) = utils.slide-counter.at(loc).first()
  h1.enumerate().map(((i, h)) => {
    let loc = h.location()
    let next = h1.at(i + 1, default: none)
    let inside(l) = _before(loc, l) and (next == none or not _before(next.location(), l))
    let subs = h2.filter(s => inside(s.location()))
    (
      body: h.body,
      number: i + 1,
      loc: loc,
      page: loc.page(),
      slide: slide-no(loc),
      subs: subs.enumerate().map(((j, s)) => (
        body: s.body,
        number: j + 1,
        loc: s.location(),
        page: s.location().page(),
        slide: slide-no(s.location()),
      )),
    )
  })
}

#let current-section() = {
  let p = here().page()
  let n = query(heading.where(level: 1)).filter(h => h.outlined and h.location().page() <= p).len()
  if n == 0 { none } else { n }
}

#let current-subsection(secs) = {
  let i = current-section()
  if i == none { return none }
  let p = here().page()
  let subs = secs.at(i - 1).subs.filter(s => s.page <= p)
  if subs.len() == 0 { none } else { subs.len() }
}

#let title-number() = {
  let depth = cfg().slide-level
  let p = here().page()
  let hs = query(heading).filter(h => h.depth <= depth and h.location().page() <= p)
  if hs.len() == 0 or hs.last().depth != depth { return none }
  let counts = (0,) * depth
  for h in hs {
    counts.at(h.depth - 1) += 1
    for k in range(h.depth, depth) { counts.at(k) = 0 }
  }
  counts
}

#let format-title-number(counts) = {
  let parts = if cfg().numbering.section { counts } else { counts.slice(1) }
  parts.map(str).join(".")
}

#let section-number(n) = if cfg().numbering.section { [#n.] } else { none }
#let subsection-number(sec, sub) = if cfg().numbering.subsection {
  if cfg().numbering.section { [#sec.#sub] } else { [#sub] }
} else { none }
