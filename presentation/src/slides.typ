// Minimalist slide layouts: title, outline, section, content, focus, closing,
// empty, and bibliography.

#import "@preview/touying:0.8.0": (
  touying-slide, touying-slide-wrapper, config-common, config-page, utils,
)
#import "@preview/sci-propos-core:0.2.0": (
  cfg, reject-unknown, tr, format-date, lang-key, fit-logo, qr-code,
)
#import "sections.typ": (
  sections, current-section, current-subsection,
  section-number, subsection-number, title-number, format-title-number,
)
#import "outline.typ": propos-outline
#import "lead.typ": lead as lead-line
#import "logos.typ": title-logo-group, title-logos-present

// ------------------------------------------------------------------ chrome

#let _section-parts(plain) = {
  let c = cfg()
  let i = current-section()
  if i == none { return () }
  let secs = sections()
  if secs.len() < i { return () }
  let s = secs.at(i - 1)
  let n = if not c.numbering.section { none } else if plain { str(i) } else { section-number(i) }
  let parts = ([#if n != none [#n ]#s.body],)
  if c.slide-level >= 3 {
    let j = current-subsection(secs)
    if j != none {
      let sn = subsection-number(i, j)
      parts.push([#if sn != none [#sn ]#s.subs.at(j - 1).body])
    }
  }
  parts
}

/// Top section label: "2. Method · 2.1 Setup".
#let section-label() = context {
  let c = cfg()
  let parts = _section-parts(false)
  if parts.len() == 0 { return none }
  text(size: c.footer-size, fill: c.muted, parts.join(tr("sep")))
}

#let _label-mode(value) = {
  if value == true { "top" } else if value == false or value == none { none } else { value }
}

#let _logo-enabled(mode, role) = {
  mode == "all" or (mode == "content" and role == "content")
}

// Keep concise titles on one line (shrink gently down to 80 %), then allow a
// clean two-line assertion headline without distortion.
#let _fit-title(body, size, width) = {
  let natural = measure(text(size: size, weight: "bold", body)).width
  let s = if natural > width and natural <= width / 0.80 {
    size * (width / natural)
  } else {
    size
  }
  text(size: s, weight: "bold", body)
}

#let _header(title, mode, has-logo) = context {
  let c = cfg()
  let logo-reserve = if has-logo and c.logo != none { 96pt } else { 0pt }
  let width = page.width - 2 * c.margin-x - logo-reserve
  let band = if mode == "top" or c.section-label == "top" { c.margin-top-label } else { c.margin-top }
  block(width: 100%, height: band - c.header-ascent, above: 0pt, below: 0pt, {
    if mode == "top" { place(top + left, dy: 12pt, section-label()) }
    if title != none {
      place(bottom + left, block(width: 100%, {
        set par(leading: 0.3em)
        block(
          width: width,
          above: 0pt,
          below: if c.title-rule { 8pt } else { 0pt },
          text(fill: c.accent, _fit-title(title, c.title-size, width)),
        )
        if c.title-rule { line(length: 100%, stroke: 0.5pt + c.rule) }
      }))
    }
  })
}

#let _fit-footer-left(item, max-h) = {
  let m = measure(item)
  if m.height > max-h and m.height > 0pt {
    fit-logo(item, height: max-h)
  } else {
    item
  }
}

// Three-zone footer: optional bottom-left identity (regular text or independent
// logo) + muted bottom-right navigation (section title + "n / N").
#let _footer(show-number, mode, show-left: true, left-fallback: none) = context {
  let c = cfg()
  set text(size: c.footer-size, fill: c.muted, weight: "regular", number-width: "tabular")
  let left-color = if c.footer-left-color == "muted" {
    c.muted
  } else if c.footer-left-color == "accent" {
    if c.has-accent { c.accent } else { c.muted }
  } else {
    c.footer-left-color
  }
  let left-raw = if not show-left or c.footer-left == none {
    none
  } else if c.footer-left == auto {
    left-fallback
  } else {
    c.footer-left
  }
  let left-item = if left-raw != none {
    _fit-footer-left(text(size: c.footer-size, fill: left-color, weight: "regular", left-raw), c.footer-logo-height)
  }
  let parts = if mode == "footer" { _section-parts(true) } else { () }
  let number = if show-number {
    let n = utils.slide-counter.get().first()
    let total = utils.last-slide-counter.final().first()
    if n <= total [#n / #total] else [#n]
  }
  let right-item = if parts.len() > 0 or number != none {
    {
      parts.join(tr("sep"))
      if number != none {
        if parts.len() > 0 { h(1.6em) }
        number
      }
    }
  }
  if left-item != none and right-item != none {
    grid(
      columns: (1fr, auto),
      column-gutter: 1.5em,
      align: (left + horizon, right + horizon),
      left-item,
      right-item,
    )
  } else if left-item != none {
    align(left + horizon, left-item)
  } else if right-item != none {
    align(right + horizon, right-item)
  }
}

#let _background(show-logo) = context {
  let c = cfg()
  if show-logo and c.logo != none {
    place(top + right, dx: -c.margin-x, dy: 16pt, fit-logo(c.logo, height: c.logo-height))
  }
}

/// Lay out a slide body: optional `#lead[...]` sits cleanly beneath the title,
/// and the evidence fills the remaining canvas.
#let compose(body, align: horizon) = {
  let kids = if body == none { () } else if body.func() == [].func() { body.children } else { (body,) }
  let has-label(k, l) = k.has("label") and k.label == l
  let leads = kids.filter(k => has-label(k, <sp-lead>))
  let rest = kids.filter(k => not has-label(k, <sp-lead>))
  let v-align = if align == none { top } else if align.y == none { top } else { align.y }
  let h-align = if align == none or align.x == none { left } else { align.x }
  leads.join()
  if leads.len() > 0 { v(12pt, weak: true) }
  if v-align in (horizon, bottom) { v(0.001fr) }
  if h-align == left { rest.join() } else { std.align(h-align, rest.join()) }
  if v-align in (horizon, top) { v(0.001fr) }
}

// ------------------------------------------------------------------ slides

/// Standard content slide (also invoked implicitly by `== Title`).
#let slide(
  title: auto,
  align: auto,
  section-label: auto,
  text-size: auto,
  show-logo: auto,
  logo-role: "content",
  show-footer-left: true,
  page-number: true,
  count: true,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  reject-unknown(bodies, (), "slide")
  assert(logo-role in ("content", "navigation", "closing"),
    message: "slide: logo-role must be \"content\", \"navigation\" or \"closing\"")
  let title = if title == auto {
    let hs = self.at("headings", default: ()).filter(h => h.depth == self.slide-level)
    if hs.len() > 0 {
      let body = hs.last().body
      [#context {
        let n = if cfg().numbering.title { title-number() } else { none }
        if n != none [#format-title-number(n)#h(0.45em)]
      }#body]
    } else { none }
  } else { title }
  let store = self.store
  let mode = _label-mode(if section-label == auto { store.section-label } else { section-label })
  let content-align = if align == auto { store.content-align } else { align }
  let logo = if show-logo == auto { _logo-enabled(store.logo-on, logo-role) } else { show-logo }
  let inst-fallback = self.info.at("institution", default: none)
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: not count),
      config-page(
        margin: (
          x: store.margin-x,
          bottom: store.margin-bottom,
          top: if mode == "top" or store.section-label == "top" { store.margin-top-label } else { store.margin-top },
        ),
        header: _header(title, mode, logo),
        footer: _footer(page-number and count, mode, show-left: show-footer-left, left-fallback: inst-fallback),
        background: _background(logo),
      ),
      config,
    ),
    repeat: repeat,
    setting: body => {
      set text(size: text-size) if text-size != auto
      setting(compose(body, align: content-align))
    },
    composer: composer,
    ..bodies.pos(),
  )
})

/// Clean title slide: centered by default, no subtitle unless provided,
/// no placeholder boxes when `logo` is omitted.
#let title-slide(
  title: auto,
  subtitle: auto,
  author: auto,
  authors: none,
  institution: auto,
  institutions: none,
  date: auto,
  extra: auto,
  image: none,
  logos: auto,
  show-logo: true,
  align: center,
  config: (:),
) = touying-slide-wrapper(self => {
  let info = self.info
  let pick(v, key) = if v == auto { info.at(key, default: none) } else { v }
  let title = pick(title, "title")
  let subtitle = pick(subtitle, "subtitle")
  let author = pick(author, "author")
  let institution = pick(institution, "institution")
  let date = pick(date, "date")
  let extra = pick(extra, "extra")
  if type(extra) not in (content, str) { extra = none }

  let text-block(c, key, width, h-align) = block(width: width, {
    set std.align(h-align)
    set text(fill: c.ink)
    if title != none {
      block(width: 100%, above: 0pt, below: 0pt, {
        set par(leading: 0.35em)
        text(size: 1.75em, weight: "bold", fill: c.accent, title)
      })
    }
    if subtitle != none {
      v(0.65em)
      block(width: 100%, above: 0pt, below: 0pt, text(size: 1.05em, fill: c.secondary, subtitle))
    }
    v(1.8em)
    set text(size: 0.95em, fill: c.ink)
    if authors != none { authors.join(h(1.1em)) } else if author != none { author }
    if institutions != none {
      v(0.45em)
      text(fill: c.secondary, institutions.enumerate().map(((i, x)) => [#super[#(i + 1)]#x]).join(linebreak()))
    } else if institution != none {
      v(0.45em)
      text(fill: c.secondary, institution)
    }
    if extra != none { v(0.45em); text(fill: c.secondary, extra) }
    if date != none { v(0.45em); text(fill: c.muted, format-date(key, date)) }
  })

  let body = context {
    let c = cfg()
    let key = lang-key(c.lang)
    let selected-logos = if logos == auto { c.title-logos } else { logos }
    let has-logos = show-logo and c.logo-on != none and title-logos-present(selected-logos, c.logo)
    if image == none {
      std.align(align + horizon, {
        if has-logos { title-logo-group(selected-logos); v(1.5em) }
        text-block(c, key, if align == center { 86% } else { 90% }, align)
      })
    } else {
      grid(
        columns: (1fr, 1.05fr),
        column-gutter: 36pt,
        align: (left + horizon, center + horizon),
        {
          if has-logos { title-logo-group(selected-logos); v(1.4em) }
          text-block(c, key, 100%, left)
        },
        block(height: 100%, width: 100%, std.align(center + horizon, image)),
      )
    }
  }

  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: not self.store.count-title),
      config-page(
        header: none,
        footer: none,
        background: none,
        margin: (x: self.store.margin-x, top: 32pt, bottom: 32pt),
      ),
      config,
    ),
    body,
  )
})

/// Outline slide.
#let outline-slide(title: auto, style: auto, config: (:)) = slide(
  title: if title == auto { context tr("outline") } else { title },
  section-label: none,
  align: horizon,
  logo-role: "navigation",
  config: config,
  propos-outline(style: style),
)

/// Clean section divider slide (disable globally with `section-slides: false`).
#let section-slide(config: (:), body) = touying-slide-wrapper(self => {
  let kids = if body == none { () } else if body.func() == [].func() { body.children } else { (body,) }
  let is-mark(k) = k.func() == metadata and type(k.value) == dictionary and "kind" in k.value
  let marks = kids.filter(is-mark)
  let inst-fallback = self.info.at("institution", default: none)
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-page(
        header: none,
        footer: _footer(true, none, show-left: true, left-fallback: inst-fallback),
        background: _background(self.store.logo-on == "all"),
        margin: (x: self.store.margin-x, top: 44pt, bottom: self.store.margin-bottom),
      ),
      config,
    ),
    {
      marks.join()
      v(1fr)
      context propos-outline(current: current-section())
      v(1fr)
    },
  )
})

/// Full-canvas slide with no title band.
#let empty-slide(
  count: true,
  show-logo: false,
  show-footer-left: auto,
  page-number: false,
  align: horizon + center,
  config: (:),
  ..bodies,
) = slide(
  title: none,
  section-label: none,
  show-logo: show-logo,
  show-footer-left: if show-footer-left == auto { page-number } else { show-footer-left },
  page-number: page-number,
  count: count,
  align: align,
  config: config,
  ..bodies,
)

/// High-contrast statement slide on dark ink (or institutional accent).
#let focus-slide(count: true, config: (:), body) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: not count),
      config-page(
        header: none,
        footer: none,
        background: none,
        fill: self.store.accent,
        margin: 56pt,
      ),
      config,
    ),
    setting: it => std.align(center + horizon, text(fill: white, size: 1.5em, weight: "bold", it)),
    body,
  )
})

/// Unified closing slide: works as a summary/conclusion slide (pass `title:` and
/// body points/figures) or as a minimal thank-you/Q&A slide (omit `title:` and body).
///
/// ```typst
/// #closing-slide(title: [Summary], contact: [name\@example.org])[
///   - First finding
///   - Second finding
/// ]
///
/// #closing-slide(contact: [name\@example.org])
/// ```
#let closing-slide(
  title: none,
  lead: none,
  contact: none,
  qr: none,
  qr-size: 86pt,
  qr-caption: none,
  show-logo: auto,
  config: (:),
  ..body,
) = {
  reject-unknown(body, (), "closing-slide")
  let content-body = body.pos().join()
  let code = if qr == none { none } else if type(qr) == str {
    qr-code(qr, size: qr-size, caption: qr-caption)
  } else { qr }

  if title == none and content-body == none and lead == none {
    empty-slide(show-logo: show-logo, page-number: true, align: center + horizon, config: config, context {
      let c = cfg()
      text(size: 1.75em, weight: "bold", fill: c.accent, tr("thanks"))
      if contact != none {
        v(1.2em)
        text(size: 0.9em, fill: c.secondary, contact)
      }
      if code != none {
        v(1.4em)
        code
      }
    })
  } else {
    slide(
      title: title,
      align: top,
      section-label: none,
      show-logo: show-logo,
      logo-role: "closing",
      config: config,
      {
        if lead != none { lead-line(lead) }
        v(0.001fr)
        if code == none {
          content-body
        } else {
          grid(
            columns: (1fr, auto),
            column-gutter: 32pt,
            align: (left + horizon, right + horizon),
            content-body,
            code,
          )
        }
        v(0.001fr)
        if contact != none {
          context block(above: 12pt, below: 0pt, text(size: 0.8em, fill: cfg().muted, contact))
        }
      },
    )
  }
}

/// References slide. Pass `bib: read("refs.bib")` or your own `bibliography(...)`.
#let bibliography-slide(
  title: auto,
  bib: none,
  style: "ieee",
  full: false,
  size: 0.78em,
  section-label: none,
  ..body,
) = slide(
  title: if title == auto { context tr("references") } else { title },
  align: top,
  section-label: section-label,
  {
    set text(size: size)
    if bib != none {
      bibliography(if type(bib) == str { bytes(bib) } else { bib }, title: none, style: style, full: full)
    } else {
      body.pos().join()
    }
  },
)
