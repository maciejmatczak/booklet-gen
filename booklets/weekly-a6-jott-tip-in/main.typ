// Weekly planner as Jottbook tip-ins: a leaf a week, glued in as the weeks come.
// Front: the week (label · habits · Tydzień · Zadania). Back: notes for the same week.
//
// Choices (all options: README.md in this folder), from the command line:
//   task build YEAR=2026 INPUTS="--input week=51" -- weekly-a6-jott-tip-in    (dated: weeks 51, 52, 53, 1 …)
//   task build INPUTS="--input dated=false" -- weekly-a6-jott-tip-in         (undated)
//   week:   ISO week number of YEAR to start with, required when dated
//   weeks:  how many weeks (leaves), default 4: one A4 sheet
//   dated:  true (default) | false → no dates, write-in lines instead
// Page 1 is the first week's front; every week is a front (odd page) and a back (even page).
#import "/lib/lib.typ": *
#import "/lib/components/week.typ": week-page, notes-page, iso-week-monday
#import "style.typ": layout, theme

#let fmt = a6-jott-tip-in
#let dated = sys.inputs.at("dated", default: "true")
#assert(dated in ("true", "false"), message: "dated must be true or false")
#let dated = dated == "true"
#let weeks = int(sys.inputs.at("weeks", default: "4"))
#assert(weeks >= 1, message: "weeks must be at least 1")

#let mondays = if dated {
  let w = sys.inputs.at("week", default: none)
  assert(w != none, message: "dated: pass the first week, e.g. task build YEAR=2026 INPUTS=\"--input week=51\" -- weekly-a6-jott-tip-in (or --input dated=false)")
  let first = iso-week-monday(year-input(), int(w))
  range(weeks).map(k => first + duration(days: 7 * k))
} else { range(weeks).map(_ => none) }

#show: booklet.with(format: fmt)

#for (i, m) in mondays.enumerate() {
  if i > 0 { pagebreak() }
  week-page(m, layout: layout, theme: theme)
  pagebreak()
  notes-page(m, layout: layout, theme: theme)
}
