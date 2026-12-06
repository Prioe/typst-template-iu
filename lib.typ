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
  // Optional pages between title page and table of contents, in this order.
  // `confidentiality`: content, or `(company: "XY")` for the handbook's
  // sample wording (Thesis-Handbuch 5.6).
  confidentiality: none,
  acknowledgements: none,
  // Content, or an array such as (german, english) for theses, which need
  // both on one page.
  abstract: none,
  // Dictionary of abbreviation to meaning; listed alphabetically.
  abbreviations: (:),
  // The result of a call to the `bibliography` function or `none`.
  bibliography: none,
  // Appendices, one level-1 heading each; shown as "Anhang A: ...".
  appendix: none,
  // Last page, after the appendices, e.g. the signed declaration as image.
  declaration: none,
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

  // Unnumbered sections outside the main text, listed in the table of contents
  let section(title, body) = {
    pagebreak(weak: true)
    heading(numbering: none, title)
    body
  }

  // iu-requirement: order of the front matter
  if confidentiality != none {
    pagebreak()
    heading(numbering: none, outlined: false, l.confidentiality)
    if type(confidentiality) == dictionary {
      (l.confidentiality-text)(confidentiality.company)
    } else { confidentiality }
  }
  if acknowledgements != none { section(l.acknowledgements, acknowledgements) }
  if abstract != none {
    section(l.abstract, if type(abstract) == array {
      abstract.join(v(1.5em))
    } else { abstract })
  }

  pagebreak(weak: true)
  {
    // iu-requirement: only level 1 bold in the table of contents
    show outline.entry.where(level: 1): set text(weight: "bold")
    outline(title: l.outline)
  }

  // iu-requirement: list of figures/tables from three figures/tables on
  context {
    if query(figure.where(kind: image)).len() >= 3 {
      section(l.figures, outline(
        title: none,
        target: figure.where(kind: image),
      ))
    }
    if query(figure.where(kind: table)).len() >= 3 {
      section(l.tables, outline(title: none, target: figure.where(kind: table)))
    }
  }
  if abbreviations.len() > 0 {
    section(l.abbreviations, table(
      columns: 2,
      stroke: none,
      inset: (x: 0pt, y: 4pt),
      column-gutter: 1.5em,
      ..abbreviations
        .pairs()
        .sorted(key: ((abbr, _)) => lower(abbr))
        .map(((abbr, meaning)) => (abbr, meaning))
        .flatten()
    ))
  }
  pagebreak(weak: true)

  // Main content with Arabic numbering, continued through the appendix
  counter(page).update(1)
  set page(numbering: "1")

  body

  if bibliography != none {
    pagebreak(weak: true)
    set heading(numbering: none)
    bibliography
  }

  if appendix != none {
    pagebreak(weak: true)
    let appendices = selector(heading.where(level: 1)).after(<iu-appendix>)
    // iu-requirement: list of appendices (without page numbers) if there are
    // several, directly before the appendices
    context {
      let found = query(appendices)
      if found.len() >= 2 {
        heading(numbering: none, l.appendices)
        for h in found {
          let n = numbering("A", counter(heading).at(h.location()).first())
          par(link(h.location())[#l.appendix #n: #h.body])
        }
      }
    }
    [#metadata("iu-appendix") <iu-appendix>]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: l.appendix, outlined: false)
    show heading.where(level: 1): it => {
      pagebreak(weak: true)
      block[#l.appendix #counter(heading).display("A"): #it.body]
    }
    appendix
  }

  if declaration != none {
    pagebreak(weak: true)
    declaration
  }
}

// A figure or table with the caption above and the source line below.
// `source` is the text after "Quelle:", e.g. [Eigene Darstellung.].
#let iu-figure(
  body,
  caption: none,
  source: none,
  kind: auto,
) = {
  let kind = if kind != auto { kind } else if body.func() == table {
    table
  } else { image }
  figure(
    // full width, so caption and source line start at the margin
    block(width: 100%, {
      align(center, body)
      if source != none {
        // iu-requirement: source below the figure, 10pt; iu-paper shows
        // <iu-source> as "Quelle" or "Source"
        align(left, text(size: 10pt)[#metadata(none)<iu-source>: #source])
      }
    }),
    kind: kind,
    caption: caption,
  )
}

// A citation without the outer parentheses, for source lines and "zitiert
// nach": "Klein et al., 2020, S. 8". Keeps a/b suffixes and the locator,
// unlike cite forms "author"/"year". Strips a trailing ")" of the citation, so
// avoid it for authors whose name ends in ")".
#let iu-cite(key, ..args) = {
  show regex("^\(|\)$"): none
  cite(key, ..args)
}
