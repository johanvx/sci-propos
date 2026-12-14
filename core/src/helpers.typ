// Minimal, high-value content helpers shared across slides, posters, and documents.

#import "config.typ": cfg
#import "strings.typ": word, lang-key

/// Fail fast on misspelled or unsupported named arguments.
#let reject-unknown(args, allowed, fn) = {
  let unknown = args.named().keys().filter(k => k not in allowed)
  assert(unknown == (), message: fn + ": unknown argument: " + unknown.join(", ")
    + ". Allowed: " + allowed.join(", "))
}

/// Localized string inside `context`.
#let tr(name) = word(lang-key(cfg().lang), name)

/// Localized string usable directly in content.
#let localized(name) = context tr(name)

/// Explicit accent emphasis. Uses the institutional accent if configured, or
/// crisp bold ink in pure-black mode.
#let hl(body) = context {
  let c = cfg()
  if c.has-accent { text(fill: c.accent, weight: "semibold", body) }
  else { text(weight: "bold", body) }
}

/// Understated emphasis block for a key equation, theorem, or finding.
/// No uppercase labels, no dashed borders, no saturated tint boxes.
#let callout(body, title: none, fill: auto, rule: true) = context {
  let c = cfg()
  let bg = if fill == auto { c.surface } else { fill }
  let stroke = if rule { (left: 1.5pt + if c.has-accent { c.accent } else { c.ink }) } else { none }
  block(
    width: 100%,
    breakable: false,
    fill: bg,
    stroke: stroke,
    inset: (x: 0.9em, y: 0.7em),
    radius: if rule { 0pt } else { 2pt },
    {
      set par(first-line-indent: 0pt)
      if title != none {
        block(above: 0pt, below: 0.4em, text(weight: "bold", fill: if c.has-accent { c.accent } else { c.ink }, title))
      }
      body
    },
  )
}

/// Quiet source or provenance attribution directly below a figure or table.
#let source(body) = context block(
  width: 100%,
  above: 0.35em,
  below: 0pt,
  text(size: cfg().source-size, fill: cfg().muted, body),
)

/// Relative size helpers.
#let large(body) = text(size: 1.18em, body)
#let small(body) = text(size: 0.84em, body)
#let tiny(body) = text(size: 0.72em, body)

/// Tighter list rhythm for dense slides or tables.
#let compact(spacing: 0.45em, body) = {
  set list(spacing: spacing)
  set enum(spacing: spacing)
  set terms(spacing: spacing)
  body
}

#let vfill = v(1fr)
#let hfill = h(1fr)

/// Prose and parenthetical citations.
#let citet(key) = cite(key, form: "prose")
#let citep(key) = cite(key, form: "normal")

/// Superscript affiliation markers: `[Ada#inst(1, 2)]`.
#let inst(..n) = super(n.pos().map(str).join(","))
