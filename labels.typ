// Wording from the IU guidelines ("Richtlinien für die Gestaltung
// wissenschaftlicher Arbeiten", "Guidelines for Structuring and Formatting
// Academic Papers") and the thesis handbooks.
#let labels = (
  de: (
    university: "IU Internationale Hochschule",
    program: "Studiengang",
    student-id: "Matrikelnummer",
    supervisor: "Betreuende Person",
    tutor: "Betreuende Person/ Tutor:in",
    date: "Abgabedatum",
    acknowledgements: "Danksagung",
    abstract: "Abstract",
    outline: "Inhaltsverzeichnis",
    figures: "Abbildungsverzeichnis",
    tables: "Tabellenverzeichnis",
    abbreviations: "Abkürzungsverzeichnis",
    bibliography: "Literaturverzeichnis",
    appendices: "Anhangsverzeichnis",
    appendix: "Anhang",
    figure: "Abb.",
    table: "Tab.",
    equation: "Gl.",
    heading: "Kap.",
    source: "Quelle",
    months: (
      "Januar",
      "Februar",
      "März",
      "April",
      "Mai",
      "Juni",
      "Juli",
      "August",
      "September",
      "Oktober",
      "November",
      "Dezember",
    ),
  ),
  en: (
    university: "IU International University of Applied Sciences",
    program: "Study programme",
    student-id: "Matriculation Number",
    supervisor: "Supervisor",
    tutor: "Supervisor/ Tutor",
    date: "Submission date",
    acknowledgements: "Acknowledgements",
    abstract: "Abstract",
    outline: "Table of Contents",
    figures: "List of Figures",
    tables: "List of Tables",
    abbreviations: "List of Abbreviations",
    bibliography: "References",
    appendices: "List of Appendices",
    appendix: "Appendix",
    figure: "Fig.",
    table: "Tab.",
    equation: "Eq.",
    heading: "Section",
    source: "Source",
    months: (
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ),
  ),
)

// "11. Mai 2027" or "11th May 2027", as in the thesis handbook examples
#let format-date(date, lang) = {
  let month = labels.at(lang).months.at(date.month() - 1)
  if lang == "de" {
    [#date.day(). #month #date.year()]
  } else {
    let d = date.day()
    let suffix = if calc.rem(calc.quo(d, 10), 10) == 1 { "th" } else {
      ("th", "st", "nd", "rd", "th", "th", "th", "th", "th", "th").at(calc.rem(
        d,
        10,
      ))
    }
    [#d#suffix #month #date.year()]
  }
}
