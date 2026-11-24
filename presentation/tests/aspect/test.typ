#import "../../lib.typ": *
#show: presentation-theme.with(
  aspect-ratio: "4-3",
  config-info(title: [Smoke test], author: [#ph[Presenter]], date: datetime(year: 2026, month: 10, day: 30)),
  files: p => path(p),
)
#title-slide()
#outline-slide()

= Background

== First slide
#lead[The point of the slide.]
- one#footnote[Author. Title. Journal (Year).]
- two

== Second slide
Plain text.

= Method

== Third
#pause
After pause.

= Summary
== Takeaways
+ A
+ B
