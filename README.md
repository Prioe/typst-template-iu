# typst-template-iu

This is a Typst template for IU (Internationale Hochschule) academic papers with
IU-compliant formatting, German and English labels, and APA bibliography style.

It follows the "Richtlinien für die Gestaltung wissenschaftlicher Arbeiten an
der IU" (Stand 01.10.2025; English version "Guidelines for Structuring and
Formatting Academic Papers", Stand 01.04.2026) and the title page template of
the Thesis-Handbuch (01.10.2026).

Known deviation: with Typst 0.15 the reference list uses a 1.5em hanging indent
instead of 1.27 cm. The template already sets 1.27 cm; it takes effect with the
next Typst release (typst/typst#8712).

## Usage

> Proper installation is not yet supported. Clone this repository to
> `~/.local/share/typst/packages/local/iu/0.1.0` for the example usage to work.

Alternatively, clone this repository and customize the template in the
`template/` directory.

## Configuration

This template exports the `iu-paper` function with the following named
arguments:

- `title`: The paper's title as content.
- `author`: The author's name as content.
- `student-id`: Matriculation number.
- `program`: Full name of the degree programme, no abbreviations.
- `course`: Course name; leave `none` for theses (the title page then says
  "Betreuende Person" instead of "Betreuende Person/ Tutor:in").
- `tutor`: Supervisor or tutor, with academic title.
- `doc-type`: Type of assessment, e.g. "Bachelorarbeit" or "Hausarbeit".
- `university`: Full university name; `auto` uses the guideline wording.
- `date`: Submission date as datetime (defaults to today).
- `lang`: `"de"` (default) or `"en"`; sets labels, hyphenation and date format.
- `logo`: IU logo as image (defaults to image("iu-logo.png")).
- `font`: defaults to Arial with Liberation Sans (same metrics) as fallback.
- `confidentiality`, `acknowledgements`, `abstract`: optional front matter,
  placed before the table of contents in this order.
  - `confidentiality: (company: "XY")` prints the Sperrvermerk with the
    sample wording of the Thesis-Handbuch (5.6); pass content for your own
    text.
  - `abstract` takes content or an array, e.g. `([German], [English])` for
    theses, which need both on one page.
- `abbreviations`: dictionary of abbreviation to meaning, listed
  alphabetically.
- `bibliography`: The result of a call to the `bibliography` function or `none`.
- `appendix`: appendices as content, one level-1 heading each; shown as
  "Anhang A: ..." with a list of appendices when there are two or more.
- `declaration`: last page after the appendices, e.g. the signed declaration
  as image.

The function also accepts a single, positional argument for the body of the
paper.

### Exposé

`iu-expose` sets an exposé in the form of the sample in the Thesis-Handbuch
(Anhang D): your details, the working title, your sections and a preliminary
reading list, without title page and table of contents. Typography and citations
are the same as in `iu-paper`.

It takes `title`, `author`, `student-id` and `program`, which are required, and
`tutor` (defaults to "N.N."), `university`, `date` (shown as month and year),
`lang`, `font` and `bibliography`. The handbook asks for research questions,
problem and objective, a short theoretical foundation, methodology and planned
structure; write them as level-1 headings. See `template/expose.typ`.

### Citations

`apa-iu.csl` (English) and `apa-iu-de.csl` (German, picked by `lang`) are the
upstream CSL APA 7 style adapted to the IU Zitierleitfaden (Stand 01.10.2026):
full dates for web sources, no retrieval dates, only the current year for
translated works, "n.d.", "Ed."/"Hrsg.", no "[Archival collection]", and in
German no comma before "&". Narrative citations
(`#cite(<key>, form: "prose")`) use "and"/"und".

- Always write the locator with its label: `@key[p. 5]` or `@key[S. 5]`.
- In figure source lines use `iu-cite`, which drops the parentheses:
  `source: [Eigene Darstellung in Anlehnung an #iu-cite(<key>, supplement: [S. 8]).]`
- Known limits from Typst's citation engine: a book chapter exported as
  `@incollection` works, but `@software`, `@standard` and `origdate` are not
  understood (use `@report` with the standard number, or a small Hayagriva
  YAML file for software and translations).

Use `iu-figure(body, caption: [...], source: [...])` for figures, code listings
and tables. It puts "Abb. 1"/"Tab. 1" and the caption above and "Quelle: ..." in
10 pt below. Figures and code listings share one counter; lists of figures and
tables appear from three entries on.

The template will initialize your package with a sample call to the `iu-paper`
function in a show rule. If you want to change an existing project to use this
template, you can add a show rule like this at the top of your file:

```typ
#import "@local/iu:0.1.0": iu-paper, iu-figure

#show: iu-paper.with(
  title: [Ein Satzsystem zur Entwirrung des wissenschaftlichen Schreibprozesses],
  author: "Max Mustermann",
  student-id: "123456789",
  doc-type: "Bachelorarbeit",
  program: "B.Sc. Informatik",
  tutor: "Dr. Anna Schmidt",
  bibliography: bibliography("refs.bib"),
)

// Your content goes below.
```

## Disclaimer

This template is provided without guarantee or warranty. The author assumes no
responsibility for the accuracy or reliability of the information contained in
this template or for the consequences of its use. Please use it at your own risk
and responsibility.

**Note**: This is an open source project created by IU International University
students. There is no official affiliation with or endorsement by IU
International University.

## Contributions

Contribution to this template is highly welcome. Please open a pull-request with
your proposed changes and do not forget to assign me, so that I get notified.

## Licence

This template is licensed under the MIT Licence. See the [LICENSE](LICENSE) file
for more information.
