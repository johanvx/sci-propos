// Lazy-loaded QR codes via tiaoma: Typst fetches tiaoma only when `qr-code` is called.

#import "config.typ": cfg

#let qr-code(url, size: auto, caption: auto) = context {
  import "@preview/tiaoma:0.3.0"
  let c = cfg()
  let size = if size == auto { c.qr-size } else { size }
  let caption = if caption == auto {
    url.replace(regex("^https?://"), "").trim("/", at: end)
  } else { caption }
  box(stack(
    dir: ttb,
    spacing: 0.45em,
    align(center, tiaoma.qrcode(url, options: (fg-color: c.ink), width: size)),
    if caption != none {
      align(center, text(
        size: c.source-size,
        fill: c.muted,
        if type(caption) == str { raw(caption) } else { caption },
      ))
    },
  ))
}
