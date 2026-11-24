// Independent title-page logos, with uniform sizing and three arrangements.

#import "@preview/sci-propos-core:0.1.0": cfg, logo-slot

#let _defaults = (
  layout: "horizontal",
  fit: "height",
  size: 44pt,
  columns: 2,
  gutter: 16pt,
)

/// Whether a title-logo option resolves to at least one item. Normalizing it
/// here prevents an empty group from leaving an orphaned gap on the title page.
#let _allowed = ("items",) + _defaults.keys()

#let title-logos-present(value, header-logo) = {
  let source = if value == auto { header-logo } else { value }
  if source == none { false }
  else if type(source) == dictionary {
    // Invalid dictionaries must reach the assertions in title-logo-group.
    source.keys().any(k => k not in _allowed) or "items" not in source or type(source.items) != array or source.items.len() > 0
  }
  else if type(source) == array { source.len() > 0 }
  else { true }
}

/// Lay out title-page logos. A single content value or an array is shorthand
/// for a dictionary with default arrangement options. `auto` reuses the
/// running header logo; `none` hides the title-page logo group.
#let title-logo-group(value) = context {
  if value == none { return none }
  let c = cfg()
  let source = if value == auto { c.logo } else { value }
  if source == none { return none }
  let spec = if type(source) == dictionary {
    source
  } else if type(source) == array {
    (items: source)
  } else {
    (items: (source,))
  }
  let unknown = spec.keys().filter(k => k not in _allowed)
  assert(unknown == (), message: "title-logos: unknown option: " + unknown.join(", ")
    + ". Allowed: " + _allowed.join(", "))
  assert("items" in spec, message: "title-logos: a dictionary needs an items array")
  let spec = _defaults + spec
  assert(spec.layout in ("horizontal", "vertical", "grid"),
    message: "title-logos: layout must be \"horizontal\", \"vertical\" or \"grid\"")
  assert(spec.fit in ("height", "width"), message: "title-logos: fit must be \"height\" or \"width\"")
  assert(type(spec.items) == array, message: "title-logos: items must be an array")
  assert(spec.items.all(item => type(item) == content or item == auto),
    message: "title-logos: items must contain content logos, or auto for the inherited logo")
  assert(type(spec.columns) == int and spec.columns > 0,
    message: "title-logos: columns must be a positive integer")
  let cells = spec.items.map(item => logo-slot(
    logo: item,
    height: if spec.fit == "height" { spec.size } else { auto },
    width: if spec.fit == "width" { spec.size } else { auto },
  ))
  if cells.len() == 0 { return none }
  let columns = if spec.layout == "horizontal" { cells.len() } else if spec.layout == "vertical" { 1 } else { spec.columns }
  grid(
    columns: (auto,) * columns,
    column-gutter: spec.gutter,
    row-gutter: spec.gutter,
    align: center + horizon,
    ..cells,
  )
}
