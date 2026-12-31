#import "base.typ": default-font, iu-base
#import "labels.typ": labels

// Exposé in the form of the sample in the thesis handbook (Anhang D): no title
// page, no table of contents, unnumbered headings, reading list at the end.
#let iu-expose(
  title: none,
  author: none,
  student-id: none,
  // Full name of the degree programme, no abbreviations.
  program: none,
  tutor: "N.N.",
  // Full name of the university; `auto` uses the guideline wording.
  university: auto,
  // Shown as month and year.
  date: datetime.today(),
  // "de" or "en": labels, hyphenation and citation style.
  lang: "de",
  font: default-font,
  // The result of a call to the `bibliography` function or `none`.
  bibliography: none,
  body,
) = {
  let required = (
    title: title,
    author: author,
    student-id: student-id,
    program: program,
  )
  for (name, value) in required {
    assert(value != none, message: "iu-expose: `" + name + "` is missing")
  }

  let l = labels.at(lang)
  set document(title: [#l.expose: #title], author: author)
  show: iu-base.with(lang: lang, font: font)

  set page(numbering: "1")
  set heading(numbering: none)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(
    above: 0.725em + 14pt,
    below: 0.725em + 4pt,
  )
  set std.bibliography(title: l.reading-list)

  if university == auto { l.university } else { university }
  parbreak()
  text(size: 16pt, weight: "bold", l.expose)
  [ (#date.display("[month]/[year]"))]
  grid(
    columns: (1fr, 1fr),
    row-gutter: 0.725em,
    [*#l.name:* #author], [*#l.student-id:* #student-id],
    [*#l.supervisor:* #tutor], [*#l.program:* #program],
  )

  heading(l.working-title)
  title

  body

  if bibliography != none {
    pagebreak(weak: true)
    bibliography
  }
}
