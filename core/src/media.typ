// Aspect-ratio-preserving logo scaling. Never draws placeholder boxes:
// pass `none` (the default) to render nothing.

/// Scale `item` uniformly to fit `height` and/or `width` without clipping.
#let fit-logo(item, height: auto, width: auto) = context {
  if item == none { return none }
  let m = measure(item)
  if m.width == 0pt or m.height == 0pt { return item }
  let hr = if height == auto { none } else { height / m.height }
  let wr = if width == auto { none } else { width / m.width }
  let ratio = if hr == none and wr == none { 1.0 }
    else if hr == none { wr }
    else if wr == none { hr }
    else { calc.min(hr, wr) }
  box(
    width: m.width * ratio,
    height: m.height * ratio,
    scale(ratio * 100%, origin: top + left, reflow: true, item),
  )
}
