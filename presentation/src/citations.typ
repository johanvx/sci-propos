// Presentation citations use complete references at the point of citation.

/// Cite a bibliography key as a numbered footnote containing the full
/// reference in the bibliography's style. The final bibliography slide can
/// stay in the deck for details, but readers can identify the source here.
#let footcite(key) = footnote({
  // The full reference is self-contained, so its footnote number need not
  // match the independently ordered entry on the bibliography slide.
  show regex("^\[\d+\]\s"): ""
  cite(key, form: "full")
})

/// Fail with migration guidance instead of restoring detached credit lines.
#let credit(body) = panic(
  "credit is no longer supported on slides. Attach #footnote[...] to cited content; "
  + "move explanations to #speaker-note[...] and keep short status labels beside the evidence."
)
