#import "labels.typ": labels

// Arial or a comparable sans-serif font. Liberation Sans has Arial's metrics;
// Typst still warns when Arial itself is missing.
#let default-font = ("Arial", "Liberation Sans")

// Typography, figures and citations shared by all document types.
#let iu-base(lang: "de", font: default-font, body) = {
  let l = labels.at(lang)
  set text(lang: lang)

  let body-size = 11pt // iu-requirement: 11pt
  // iu-requirement: 1.5 line spacing as Word sets it: 1.5 x Arial's line
  // height of 1.15em, i.e. 1em of text plus 0.725em leading
  let leading = 0.725em
  // Word adds a paragraph's space after to the next one's space before;
  // `gap` turns such Word spacing into Typst block spacing.
  let gap(word-spacing) = leading + word-spacing
  let spacing = gap(6pt) // iu-requirement: 6pt after each paragraph

  set text(
    font: font,
    size: body-size,
    fill: black, // iu-requirement: single-color black
    hyphenate: true, // iu-requirement: hyphenation
    overhang: false, // iu-requirement: exact 2cm margins, no protrusion
    // Emulate Word's line spacing: https://github.com/typst/typst/issues/4224#issuecomment-2755913480
    top-edge: 1em,
    bottom-edge: 0em,
  )

  set par(
    justify: true, // iu-requirement: justified
    leading: leading,
    spacing: spacing,
    first-line-indent: 0pt,
    linebreaks: "optimized",
  )

  set page(
    paper: "a4",
    margin: (top: 2cm, left: 2cm, right: 2cm, bottom: 2cm), // iu-requirement: 2cm margins
    numbering: none, // Will be set per section
    number-align: center,
  )

  // iu-requirement: left-aligned, bold; 16/14/11pt; 12pt before, 12pt (level 1)
  // or 6pt (levels 2 and 3) after
  set heading(numbering: "1.1")
  show heading: set text(weight: "bold")
  show heading: set block(sticky: true)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set block(
    above: gap(6pt + 12pt),
    below: gap(12pt),
  )
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(
    above: gap(6pt + 12pt),
    below: gap(6pt),
  )
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 3): set block(
    above: gap(6pt + 12pt),
    below: gap(6pt),
  )

  // iu-requirement: "Abb. 1 Titel" above the figure, left-aligned; source below
  set figure(numbering: "1")
  set figure.caption(position: top, separator: h(0.75em))
  show figure.caption: set align(left)

  // `iu-figure` files everything except tables under `image`, so diagrams,
  // screenshots and code listings share one "Abb." counter.
  show figure.where(kind: image): set figure(supplement: l.figure, gap: leading)
  show figure.where(kind: raw): set figure(supplement: l.figure, gap: leading)
  show figure.where(kind: table): set figure(supplement: l.table, gap: leading)
  show <iu-source>: l.source

  set math.equation(numbering: "1", supplement: l.equation) // iu-requirement: Not specified, set to match figures/tables
  set heading(supplement: l.heading) // iu-requirement: Not specified, set to match figures/tables

  // Default table style
  show table.cell.where(y: 0): strong
  set table(
    align: left,
    inset: (x: 8pt, y: 5pt),
    stroke: (_, y) => (
      top: if y <= 1 { 1pt } else { 0pt },
      bottom: 1pt,
    ),
  )

  show footnote.entry: set text(size: 10pt) // iu-requirement: 10pt for footnotes

  show quote.where(block: true): set pad(left: 1.27cm) // iu-requirement: 1.27cm indent for block quotes

  set outline(indent: auto)
  set outline.entry(fill: repeat([.], gap: 0.25em))
  show outline: set par(justify: false) // iu-requirement: lists left-aligned

  // iu-requirement: Zitierleitfaden 2026; German differs in "&" punctuation
  set std.bibliography(
    title: l.bibliography,
    style: if lang == "de" { "/apa-iu-de.csl" } else { "/apa-iu.csl" },
  )
  // iu-requirement: "und"/"and" in narrative citations (hayagriva#188)
  show cite.where(form: "prose"): it => {
    show " & ": if lang == "de" { " und " } else { " and " }
    it
  }
  // iu-requirement: 1.27cm hanging indent. Typst 0.15 ignores this and uses
  // 1.5em; fixed upstream in typst/typst#8712 (after 0.15.1).
  show std.bibliography: set par(hanging-indent: 1.27cm)

  body
}
