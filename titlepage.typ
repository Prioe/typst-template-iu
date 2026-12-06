#import "labels.typ": format-date, labels

// Layout follows the title page templates in the IU guidelines (Anhang C) and
// the thesis handbook (Anhang A): centered, only the listed items, no number.
#let iu-titlepage(
  title: none,
  author: none,
  student-id: none,
  program: none,
  course: none,
  tutor: none,
  doc-type: none,
  university: auto,
  date: datetime.today(),
  logo: none,
  lang: "de",
) = {
  let l = labels.at(lang)
  let university = if university == auto { l.university } else { university }
  // theses have no course name and say "Betreuende Person" without "Tutor:in"
  let tutor-label = if course == none { l.supervisor } else { l.tutor }

  set page(numbering: none)
  set align(center)
  set text(size: 12pt)
  set par(justify: false, spacing: 1.2em)

  if logo != none {
    set image(width: 4.5cm)
    logo
  }
  v(1fr)

  if doc-type != none { par(doc-type) }
  if course != none { par(course) }
  v(1fr)

  par(university)
  if program != none { par[#l.program: #program] }
  v(1fr)

  par(text(size: 16pt, weight: "bold", title))
  v(1fr)

  par(author)
  if student-id != none { par[#l.student-id: #student-id] }
  v(0.5fr)

  if tutor != none { par[#tutor-label: #tutor] }
  par[#l.date: #format-date(date, lang)]
  v(1.5fr)
}
