// Calendar for the Jottbook insert, for a given year: a day list for writing in, one row per day on the library grid.
//
// Choices (defaults below; all options: README.md in this folder), from the command line:
//   task build YEAR=2027 -- calendar-a6-jott-insert          (the year is required; its data: task data YEAR=2027)
//   task build YEAR=2027 INPUTS="--input paging=month" -- calendar-a6-jott-insert
//   grid:    3.55mm (3.55 mm grid, a day is 4 rows) | 5mm (5 mm grid, 2 rows a day: not implemented yet)
//   paging:  rolling (days just continue) | month (each month starts a new spread)
//   month:   1–12 → only that month of YEAR, e.g. YEAR=2026 INPUTS="--input month=12" (default: the whole year)
//   calibrate: true → instead of the calendar, a calibration sheet for the day-off fill (calibration.typ)
#import "/lib/lib.typ": *
#import "style.typ": presets, theme
#import "/lib/components/day-list.typ": *
#import "calibration.typ": calibration-pages

#let grid-choice = sys.inputs.at("grid", default: "3.55mm")
#let paging = sys.inputs.at("paging", default: "rolling")
#assert(grid-choice in presets, message: "grid must be one of: " + presets.keys().join(", "))
#let preset = presets.at(grid-choice)
#let year = year-input()
#let data = calendar-data(year)
#let calibrate = sys.inputs.at("calibrate", default: "false") == "true"

#let fmt = a6-jott-insert
#let month = sys.inputs.at("month", default: none)
#let month = if month != none { int(month) }
#assert(month == none or month in range(1, 13), message: "month must be 1–12")
#let from = datetime(year: year, month: if month != none { month } else { 1 }, day: 1)
// the last day of the month: the day before the 1st of the next one
#let to = if month == none { datetime(year: year, month: 12, day: 31) } else if month == 12 {
  datetime(year: year, month: 12, day: 31)
} else { datetime(year: year, month: month + 1, day: 1) - duration(days: 1) }

#show: booklet.with(format: fmt)

#if calibrate {
  calibration-pages(preset, theme)
} else {
  // Page 1 (right): title. The day list starts on page 2, a left page, so spreads stay together.
  title-page(year, theme, ..if month != none { (span: months-nom.at(month - 1)) })
  for days in paginate(from, to, days-per-page(preset, fmt), paging: paging) {
    pagebreak()
    day-list-page(days, preset, theme, data)
  }
}
