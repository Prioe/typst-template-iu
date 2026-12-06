#import "labels.typ": labels
#import "titlepage.typ": *

// Main IU Paper Template Function
#let iu-paper(
  title: none,
  author: none,
  student-id: none,
  // Full name of the degree programme, no abbreviations.
  program: none,
  // Course name; leave `none` for theses.
  course: none,
  tutor: none,
  // Type of assessment, e.g. "Bachelorarbeit" or "Hausarbeit".
  doc-type: none,
  // Full name of the university; `auto` uses the guideline wording.
  university: auto,
  date: datetime.today(),
  // "de" or "en": labels, hyphenation and date format.
  lang: "de",
  logo: image("iu-logo.png"),
  // Arial or a comparable sans-serif font. Liberation Sans has Arial's
  // metrics; Typst still warns when Arial itself is missing.
  font: ("Arial", "Liberation Sans"),
  // The result of a call to the `bibliography` function or `none`.
  bibliography: none,
  body,
) = {
  let l = labels.at(lang)
  set document(title: title, author: author)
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

  show figure.where(kind: image): set figure(supplement: l.figure, gap: leading)
  show figure.where(kind: raw): set figure(supplement: l.figure, gap: leading)
  show figure.where(kind: "iu-figure"): set figure(
    supplement: l.figure,
    gap: leading,
  )
  show figure.where(kind: table): set figure(supplement: l.table, gap: leading)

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

  set std.bibliography(title: l.bibliography, style: "/apa-iu.csl")
  // iu-requirement: 1.27cm hanging indent. Typst 0.15 ignores this and uses
  // 1.5em; fixed upstream in typst/typst#8712 (after 0.15.1).
  show std.bibliography: set par(hanging-indent: 1.27cm)

  // Title page with Roman numbering
  counter(page).update(1)
  set page(numbering: "I")

  iu-titlepage(
    title: title,
    author: author,
    student-id: student-id,
    program: program,
    course: course,
    tutor: tutor,
    doc-type: doc-type,
    university: university,
    date: date,
    logo: logo,
    lang: lang,
  )

  pagebreak()
  {
    // iu-requirement: only level 1 bold in the table of contents
    show outline.entry.where(level: 1): set text(weight: "bold")
    outline(title: l.outline)
  }

  // „Ein Tabellenverzeichnis muss ab drei Tabellen und ein Abbildungsverzeichnis ab drei Abbildungen aufgeführt werden“
  context {
    if query(figure.where(kind: "iu-figure")).len() >= 3 {
      pagebreak()
      outline(
        title: [#heading(outlined: true)[#l.figures]],
        target: figure.where(kind: "iu-figure"),
      )
    }
    if query(figure.where(kind: table)).len() >= 3 {
      pagebreak()
      outline(
        title: [#heading(outlined: true)[#l.tables]],
        target: figure.where(kind: table),
      )
    }
  }
  pagebreak()

  // Main content with Arabic numbering
  counter(page).update(1)
  set page(numbering: "1")

  body

  // Bibliography section
  if bibliography != none {
    pagebreak()
    set heading(numbering: none)
    bibliography
  }
}

#let iu-figure(
  body,
  caption: none,
  source-caption: none,
) = {
  figure(
    // full width, so caption and source line start at the margin
    block(width: 100%, {
      align(center, body)
      if source-caption != none {
        // iu-requirement: source below the figure, 10pt
        align(left, text(size: 10pt, source-caption))
      }
    }),
    kind: "iu-figure",
    caption: caption,
  )
}
