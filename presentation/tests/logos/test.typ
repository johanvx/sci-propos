// Compile four times to verify the corner-logo roles:
//   --input logo-mode=all|content|title-closing|none
// Expected: 5 pages. The independent title logo stays on page 1. In "all",
// every later page has the corner logo. In "content", only page 4 has it. In
// "title-closing", only page 5 has it. In "none", no later page has it.
#import "../../lib.typ": *

#let logo-mode = sys.inputs.at("logo-mode", default: "content")
#show: presentation-theme.with(
  config-info(title: [Logo modes], author: [Presenter]),
  logo: rect(width: 60pt, height: 20pt, fill: rgb("#00561f")),
  logo-on: if logo-mode == "none" { none } else { logo-mode },
)

#title-slide()
#outline-slide()

= Section

== Content
Evidence.

#conclusion-slide(
  lead: [In summary, the logo mode controls the corner mark],
  points: ([One point],),
  contact: none,
  questions: none,
)
