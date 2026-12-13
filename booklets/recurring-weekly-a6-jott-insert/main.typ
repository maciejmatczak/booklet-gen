// Recurring chores, weekly, for the Jottbook insert (Alastair method): one quarter (or one month) per page,
// its weeks beside the chore names. Every page has its own chores.
//
// Choices (all options: README.md in this folder), from the command line:
//   task build YEAR=2027 INPUTS="--input quarter=1" -- recurring-weekly-a6-jott-insert
//   task build YEAR=2026 INPUTS="--input month=12" -- recurring-weekly-a6-jott-insert
//   quarter: 1–4 → the quarter's weeks (13 or 14)
//   month:   1–12 → only that month's weeks (4 or 5); give quarter or month, not both.
//            A week belongs to the quarter (month) of its Monday.
//   pages:   recurring pages after the cover (default 3, 63 chores), rounded up so no page is blank: 3, 7, 11 …
// Page 1 is the cover; the recurring pages follow, from page 2 (a left page), so pages 2|3 are a spread.
// Page 4, the last, is a recurring page too (the booklet's back).
#import "/lib/lib.typ": *
#import "/lib/components/day-list.typ": months-nom
#import "/lib/components/recurring.typ": recurring-page, recurring-cover, quarter-mondays, month-mondays, quarter-name, week-cols
#import "style.typ": layout, theme

#let year = year-input()
#let quarter = sys.inputs.at("quarter", default: none)
#let month = sys.inputs.at("month", default: none)
#assert((quarter == none) != (month == none), message: "pass the quarter or the month, e.g. task build YEAR=2027 INPUTS=\"--input quarter=1\" -- recurring-weekly-a6-jott-insert")
// no blank pages: the recurring pages fill the booklet up to a multiple of 4 (with the cover)
#let pages = calc.ceil((1 + int(sys.inputs.at("pages", default: "3"))) / 4) * 4 - 1

#let (period, ds) = if quarter != none {
  let q = int(quarter)
  assert(q in range(1, 5), message: "quarter must be 1–4")
  (quarter-name(q), quarter-mondays(year, q))
} else {
  let m = int(month)
  assert(m in range(1, 13), message: "month must be 1–12")
  (months-nom.at(m - 1), month-mondays(year, m))
}
#let cols = week-cols(ds)
#let heads = (title: str(year) + " – " + period, name: "co", interval: "ile") // "2027 – kw. I"

#show: booklet.with(format: a6-jott-insert)

#recurring-cover("zadania cykliczne", str(year), "tygodnie · " + period, theme.cover)
#for _ in range(pages) {
  pagebreak()
  recurring-page(cols, layout.step, layout, theme, heads)
}
