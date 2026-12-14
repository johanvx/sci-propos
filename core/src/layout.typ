// Minimal layout primitives: multi-column grids / small multiples, remaining
// space, aspect-preserving scaling, and direct call-out annotations on figures.

#import "config.typ": cfg

/// Multi-column layout (2, 3, or N columns) for side-by-side comparisons and
/// Tufte-style small multiples.
///
/// ```typst
/// #cols[Left figure][Right explanation]
/// #cols(ratios: (1.4fr, 1fr))[Plot][Key takeaways]
/// #cols(gutter: 1em)[Case A][Case B][Case C]
/// ```
#let cols(..bodies, ratios: auto, gutter: 1.4em, align: left + top) = {
  let items = bodies.pos()
  let widths = if ratios == auto { (1fr,) * items.len() } else { ratios }
  grid(columns: widths, column-gutter: gutter, align: align, ..items)
}

/// Fill the vertical space left on a slide. `fn` receives `(width:, height:)`.
#let remaining(fn) = block(width: 100%, height: 1fr, above: 0pt, below: 0pt, layout(fn))

/// Uniformly scale `body` to fit inside `width` x `height` without distortion.
#let scale-to-fit(body, width: 100%, height: 100%) = layout(size => {
  let w = if type(width) in (relative, ratio) { size.width * width } else { width }
  let h = if type(height) in (relative, ratio) { size.height * height } else { height }
  let natural = measure(body)
  if natural.width == 0pt or natural.height == 0pt { return body }
  let factor = calc.min(w / natural.width, h / natural.height)
  block(
    width: w, height: h, above: 0pt, below: 0pt,
    align(center + horizon, scale(factor * 100%, reflow: true, body)),
  )
})

/// Direct call-out annotations on a figure or diagram (Tufte direct labeling).
///
/// ```typst
/// #annotate(image("rig.svg", height: 220pt),
///   (x: 35%, y: 40%, dx: 80pt, dy: -35pt, label: [Inlet]),
///   (x: 70%, y: 65%, dx: 60pt, dy: 30pt, label: [Sensor]))
/// ```
#let annotate(body, ..notes, color: auto, size: auto) = context {
  let c = cfg()
  let line-color = if color == auto { if c.has-accent { c.accent } else { c.secondary } } else { color }
  let m = measure(body)
  box(width: m.width, height: m.height, {
    body
    for n in notes.pos() {
      let px = m.width * n.x
      let py = m.height * n.y
      let dx = n.at("dx", default: 72pt)
      let dy = n.at("dy", default: -32pt)
      let lx = px + dx
      let ly = py + dy
      let w = c.at("annotate-stroke", default: 0.85pt)
      place(top + left, line(start: (px, py), end: (lx, ly), stroke: w + line-color))
      place(top + left, dx: px - 2.4 * w, dy: py - 2.4 * w, circle(radius: 2.4 * w, fill: line-color))
      let lab = box(
        fill: c.paper,
        inset: (x: 3pt, y: 1.5pt),
        text(size: if size == auto { 0.82em } else { size }, fill: c.ink, n.label),
      )
      let lm = measure(lab)
      let ox = if dx >= 0pt { 0pt } else { -lm.width }
      let oy = if dy >= 0pt { 0pt } else { -lm.height }
      place(top + left, dx: lx + ox, dy: ly + oy, lab)
    }
  })
}
