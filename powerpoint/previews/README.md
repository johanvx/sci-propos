# Presentation preview renders

`sheet-sans.png` and `sheet-serif.png` show all 21 slides of their respective
style guides. macOS Quick Look produced these renders from one-slide copies of
the rebuilt decks. The hidden instruction slide is visible in these copies.

Quick Look does not render every native PowerPoint object. Some chart bars and
code runs are absent in these images. The `.potx` files retain those native
objects. Run `powerpoint/source/validate.py` separately after a build to check
placeholder correspondence, footer coordinates and logo bounds. Use PowerPoint
or LibreOffice for an authoritative application render before a release.

`sheet-posters-sans.png` covers the poster templates and does not use this
one-slide Quick Look workflow.
