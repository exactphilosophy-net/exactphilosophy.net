### LICENSE

Everything here, unless specifically mentioned, is:

Copyright 2002-now Alain Stalder.<br>
All rights reserved.

This means that, as with any published documents, you are allowed
to quote short passages, but not any larger portions of this work.

# exactphilosophy.net

This repo contains the source of my website
[**exactphilosophy.net**](https://www.exactphilosophy.net/).

With the following omissions:

- `artemis/perma/web*.zip`
- `source/noindex/books/{xphi|ste}*.pdf`
- `source/noindex/odyssey/{<venue>}{.html|/}`
- `source/shared/vnu/vnu.jar`

It is mostly pdfLaTeX and HTML with images, built with basic bash.

I am first publishing this in late December 2025 also to set sort
of a fixed point, influenced by what Donald E. Knuth did in 1990
with the trinity TeX, METAFONT and Computer Modern fonts:

- Donald E. Knuth. [_The Future of TeX and METAFONT_](https://www.tug.org/TUGboat/tb11-4/tb30knut.pdf).
  TUGboat, Volume 11 (1990), No. 4.

I may publish an <span style="color:gray">exactphilosophy.net series</span>
of pocket books in the future, most likely immediately based on LuaLaTeX
with the font Alte Haas Grotesk, but that would only marginally influence
the website, and I still hope to do some research, never say never.

### update 2026-12-31

This year I switched to LuaLaTeX via the LaTeX package
[cmgraded](https://ctan.org/pkg/cmgraded) that I wrote
myself and which essentially preserves the quality of the
original CM fonts with METAFONT blackening.
I even wrote a 3-page article about this for TUGboat:

- Alain Stalder. [_A cmgraded Odyssey_](https://tug.org/TUGboat/tb47-3/tb147stalder-cmgraded.pdf).
  TUGboat, Volume 147 (2026), No. 3.

In early October I seemingly (?) recovered my core idea
in close to its original form
and now things seem to be gently growing again.

A bit later, I replaced Type 1 cmgraded math with a slightly
patafont-blackened  version of “New Computer Modern Math”,
in the very few places math symbols appear at all,
plus is presumably will be used in the future xphi series,
while I hope to write ELEMENTAL first in the time to come next…

See the timeline for more details…

Updated omissions:

- `art/perma/web*.zip`
- `series/series/v{<vol>}/{en|de}-isbn.txt`
- `source/noindex/books/{xphi|ste}*.pdf`
- `source/noindex/odyssey/{<venue>}{.html|/}`
