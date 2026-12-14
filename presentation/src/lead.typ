// Optional concise lead / takeaway line directly beneath the slide title.
// No intrusive warning badges; stays visually subordinate to the main title.

#import "@preview/sci-propos-core:0.2.0": cfg

#let lead(body) = [#block(width: 100%, above: 0pt, below: 0pt, context {
  let c = cfg()
  set text(size: c.lead-size, weight: "regular", fill: c.secondary)
  set par(leading: 0.45em)
  body
})<sp-lead>]
