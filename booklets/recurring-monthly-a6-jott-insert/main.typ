// Recurring chores, monthly, for the Jottbook insert (Alastair method): a year of months on one page,
// beside the chore names. Every page has its own chores.
//
// Choices (all options: README.md in this folder), from the command line:
//   task build YEAR=2027 -- recurring-monthly-a6-jott-insert                                   (January–December 2027)
//   task build YEAR=2026 INPUTS="--input month=12 --input months=2" -- recurring-monthly-a6-jott-insert
//                                                                             (December 2026 – January 2027)
//   month:  1–12, the first month (default 1)
//   months: how many months (default 12; up to 14 fit), running on into the next year
//   pages:  recurring pages after the cover (default 3, 63 chores), rounded up so no page is blank: 3, 7, 11 …
// Page 1 is the cover; the recurring pages follow, from page 2 (a left page), so pages 2|3 are a spread.
// Page 4, the last, is a recurring page too (the booklet's back).
#import "/lib/lib.typ": *
#import "/lib/components/recurring.typ": recurring-page, recurring-cover, month-span, month-span-cols, month-short, quarter-name
#import "style.typ": layout, theme

#let year = year-input()
#let month = int(sys.inputs.at("month", default: "1"))
#assert(month in range(1, 13), message: "month must be 1–12")
#let months = int(sys.inputs.at("months", default: "12"))
#assert(months >= 1, message: "months must be at least 1")
// no blank pages: the recurring pages fill the booklet up to a multiple of 4 (with the cover)
#let pages = calc.ceil((1 + int(sys.inputs.at("pages", default: "3"))) / 4) * 4 - 1

#let span = month-span(year, month, months)
#let cols = month-span-cols(span)
#let (first, last) = (span.first(), span.last())
#let years = if first.at(0) == last.at(0) { str(year) } else { str(first.at(0)) + "–" + str(calc.rem(last.at(0), 100)) }
// the span in words, when it isn't one whole calendar year: "kw. I" for a quarter, else "gru 2026 – sty 2027"
#let is-quarter = months == 3 and calc.rem(month - 1, 3) == 0
#let span-text = if month == 1 and months == 12 { none } else if is-quarter { quarter-name(int((month - 1) / 3) + 1) } else {
  month-short(first.at(1)) + " " + str(first.at(0)) + " – " + month-short(last.at(1)) + " " + str(last.at(0))
}
#let heads = (title: if span-text == none { str(year) } else if is-quarter { str(year) + " – " + span-text } else { span-text }, name: "co", interval: "ile")

#show: booklet.with(format: a6-jott-insert)

#recurring-cover("zadania cykliczne", years, "miesiące" + if span-text != none { " · " + span-text }, theme.cover)
#for _ in range(pages) {
  pagebreak()
  recurring-page(cols, layout.step, layout, theme, heads)
}
