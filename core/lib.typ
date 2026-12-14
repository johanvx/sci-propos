// sci-propos-core: shared palette, fonts, language strings, typography, and
// minimal layout primitives for sci-propos-presentation, sci-propos-writing,
// and sci-propos-poster.

#import "src/config.typ": palette, chart-colors, defaults, resolve-accent, sp-config, cfg
#import "src/fonts.typ": candidates, resolve-fonts
#import "src/strings.typ": strings, lang-key, text-lang, word, format-date
#import "src/helpers.typ": (
  reject-unknown, tr, localized, hl, callout, source,
  small, tiny, large, compact, vfill, hfill, citet, citep, inst,
)
#import "src/style.typ": sp-style
#import "src/layout.typ": cols, remaining, scale-to-fit, annotate
#import "src/media.typ": fit-logo
#import "src/qr.typ": qr-code
