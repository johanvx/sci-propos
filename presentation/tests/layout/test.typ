// Layout regressions: the first title hides config-info's subtitle, title and
// header logos are independent, and every multi-logo arrangement compiles.
// Expected: 11 pages. Check uniform logo sizes, centered title metadata,
// bracketed footnotes, and identical footer positions on pages 3 and 4.
#import "../../lib.typ": *

#let green-logo = rect(width: 60pt, height: 20pt, fill: rgb("#00561f"))
#let wide-logo = rect(width: 80pt, height: 20pt, fill: rgb("#8a4b08"))
#let tall-logo = rect(width: 30pt, height: 45pt, fill: rgb("#3568a8"))

#show: presentation-theme.with(
  config-info(
    title: [Layout test],
    subtitle: [Opt-in subtitle],
    author: [Presenter],
    institution: [Department, University],
    date: [30 October 2026],
  ),
  logo: green-logo,
  title-logos: (items: (wide-logo, tall-logo), layout: "horizontal", fit: "height", size: 36pt),
)

#title-slide()
#outline-slide()

= One
#speaker-note[This explanation stays in the notes, not on the outline or section page.]

== Citation
#lead[The sources support this claim#footnote[Another author. Another title. Journal (Year).]]
Some content#footnote[Author. Title. Journal (Year).]

A full citation uses the bibliography style#footcite(<alley2013>).

== Long reference
#lead[Long references remain clear of the page counter]
Some content#footnote[#ph[Author with a long name]. #ph[Title of a long journal article with a descriptive subtitle and additional information]. #ph[Journal with a long title] #ph[Volume] (#ph[Number]), #ph[Pages] (#ph[Year]). #ph[DOI or other persistent identifier].]

#title-slide(title: [Vertical logos], subtitle: auto,
  logos: (items: (wide-logo, tall-logo), layout: "vertical", fit: "width", size: 60pt))

#title-slide(title: [Grid logos],
  logos: (items: (wide-logo, tall-logo, green-logo), layout: "grid", fit: "height", size: 30pt, columns: 2))

#title-slide(title: [Empty logo group], logos: ())

#title-slide(title: [Image and logo], image: rect(width: 160pt, height: 120pt, fill: luma(230)), logos: (wide-logo,))

#title-slide(title: [Hidden logo group], show-logo: false)

#bibliography-slide(bib: read("refs.bib"))
