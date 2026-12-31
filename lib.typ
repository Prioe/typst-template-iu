#import "base.typ": default-font, iu-base
#import "expose.typ": iu-expose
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
  font: default-font,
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
  show: iu-base.with(lang: lang, font: font)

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
