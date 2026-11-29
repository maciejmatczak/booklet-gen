// Calibration sheet, on the booklet's own format: 8 pages, one A4 sheet. Print from SumatraPDF,
// as spreads in order (not the booklet imposition):
//   task print YEAR=2027 INPUTS="--input calibrate=true --input order=reading" -- calendar-a6-jott-insert
// (the made-up days are fixed in 2027, whatever the year)
//
// Every page shows the same days, 25 October – 2 November 2027, with made-up notes so that every
// annotation case is on the page (see _sample below). Everything not under test is the theme as it is.
//   notes' ink: front 2–5 85 / 70 / 60 / 50 %; back 6 | 7 solid | 50 % as a spread, 8 40 %, 1 35 %
//   (the day-off fill was round 1: 4 %, in the theme)
// Reading order puts pages 2–5 on the front (2 3 / 4 5) and 6, 7, 8, 1 on the back (6 7 / 8 1).
// Goal: the faintest look that still prints well.
#import "/lib/lib.typ": *
#import "/lib/components/day-list.typ": day-list-page, days-between

// ---- made-up days: every annotation case ----
// top (from the first row): week number · month name (one line), holidays, observances
// bottom (from the last row): birthdays and name days, at most 2 rows, the last takes the rest
#let _d(m, d) = datetime(year: 2027, month: m, day: d)
#let _none = (holidays: (), observances: (), birthdays: (), namedays: ())
#let _sample = (
  // Mon: week number only · one birthday
  "10-25": _none + (birthdays: ("Anna Nowak",)),
  // Tue: one observance · one name day
  "10-26": _none + (observances: ("Dzień Kundelka",), namedays: ("Tadeusz",)),
  // Wed: a holiday on a weekday (day off) · two people
  "10-27": _none + (holidays: ("Święto Próbne",), birthdays: ("Ewa Wiśniewska",), namedays: ("Iwona",)),
  // Thu: long holiday + observance (top full) · two people (bottom full)
  "10-28": _none + (holidays: ("Wniebowzięcie Najświętszej Marii Panny",), observances: ("Dzień Szkolny",),
    birthdays: ("Jan Kowalczyk",), namedays: ("Szymon",)),
  // Fri: three top notes with two people: the second top row takes the rest · three people: the last row too
  "10-29": _none + (observances: ("Dzień Internetu", "Dzień Kota", "Noc Muzeów"),
    birthdays: ("Ola Lis", "Piotr Zając"), namedays: ("Wioletta",)),
  // Sat: plain weekend
  "10-30": _none,
  // Sun: two observances · four people (overflow)
  "10-31": _none + (observances: ("Halloween", "Zmiana czasu na zimowy"),
    birthdays: ("Marta Kot", "Adam Sowa"), namedays: ("Urszula", "Krzysztof")),
  // Mon 1st: week number and month on one line · holiday
  "11-01": _none + (holidays: ("Uroczystość Wszystkich Świętych",)),
  // Tue: nothing
  "11-02": _none,
)
#let _get(d) = _sample.at(d.display("[month]-[day]"), default: _none)
#let sample-data = (
  info: d => (holidays: _get(d).holidays, observances: _get(d).observances),
  family: d => (birthdays: _get(d).birthdays, namedays: _get(d).namedays),
)

// ---- what each page varies: the notes' ink (marking, holidays, people + icons) ----
// Round 1 (fill): 4 % chosen, now in the theme. Round 2: note grey, all at the chosen fill.
#let _grey(p) = t => t + (
  marking: t.marking + (fill: ink(p)),
  holiday: t.holiday + (fill: ink(p)),
  person: t.person + (fill: ink(p)),
)

// In page order. Front 2–5: the ladder; back: 6 | 7 a spread solid | 50 %, then 8 and 1.
#let variants = (
  ("1 · notes 35 %", _grey(35%)),
  ("2 · notes 85 %", _grey(85%)),
  ("3 · notes 70 %", _grey(70%)),
  ("4 · notes 60 %", _grey(60%)),
  ("5 · notes 50 %", _grey(50%)),
  ("6 · notes solid black", t => t),
  ("7 · notes 50 %", _grey(50%)),
  ("8 · notes 40 %", _grey(40%)),
)

#let calibration-pages(preset, theme) = {
  let days = days-between(_d(10, 25), _d(11, 2))
  for (i, (label, vary)) in variants.enumerate() {
    if i > 0 { pagebreak() }
    day-list-page(days, preset, vary(theme), sample-data)
    // the variant, in the bottom margin under the list
    place(bottom + left, dy: 4mm, txt(sizes.small, strong(label)))
  }
}
