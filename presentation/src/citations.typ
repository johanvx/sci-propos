// Footnote citations on slides: full bibliography-formatted reference attached
// cleanly to the cited claim.

#let footcite(key) = footnote({
  show regex("^\[\d+\]\s"): ""
  cite(key, form: "full")
})
