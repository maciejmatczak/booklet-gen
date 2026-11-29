// Booklet styles for weekly-a6-jott-insert, on top of /lib/style.typ.
#import "/lib/lib.typ": *

// ---- page layout: rows of the 3.55 mm grid, top to bottom (38 rows in the 135 mm working height) ----
// Every count is in grid cells; the build checks that the rows fit the format.
#let layout = (
  step: steps.weeks,
  label-rows: 1,          // week label band
  habit-head-rows: 3,     // habit names are written here
  // habit table: one row a day (7)
  section-rows: 1,        // Tydzień and Zadania heading bands
  day-rows: (2, 2, 2, 2, 2, 4, 4), // Tydzień: Mon–Fri 2 rows (one written line), Sat–Sun 4
  // Zadania: whatever is left
  habit-label-cells: 1,   // weekday letter column of the habit table; the rest are habits
  day-label-cells: 2,     // Tydzień: date (left cell, right-aligned) + weekday letter (right cell, centred)
  min-habits: 16,         // the build fails below this
)

// ---- theme: every look choice of this booklet, by role (the only place to change the look) ----
// Text on grid rows has no fixed size: it comes from the grid (lib/style.typ → grid-size), times `scale`.
#let theme = (
  // heading bands: week label, Tydzień, Zadania
  week: (font: fonts.text, weight: "bold", tracking: 0.3pt),            // T48
  dates: (font: fonts.text, scale: 0.85),                               // 23 – 29 listopada 2026
  heading: (font: fonts.text, weight: "bold", tracking: 0.3pt),         // Tydzień, Zadania (centred)
  band-fill: ink(8%),                                                   // heading rows (screen pick; calibrate W3)
  band-rule: pen("strong"),                                             // 1 pt black above every band
  // day labels
  day-number: (font: fonts.text),
  weekday: (font: fonts.text, scale: 0.85),                             // P W Ś C P S N
  day-off: (weight: "bold"),                                            // added on Saturday and Sunday
  day-off-fill: ink(4%),                                                // weekday column on the weekend (as the calendar)
  number-inset: 0.4mm,                                                  // date: right edge this far inside its cell
  // habit table
  column-fill: ink(4%),                                                 // every other habit column
  rules: (
    frame: rule("strong"),     // habit table outline, under its header
    label: rule("regular"),    // right of the weekday letters
    column: rule("quiet"),     // between habit columns
    day: rule("quiet"),        // between days (table and Tydzień)
    weekend: rule("regular"),  // before Saturday; under a heading band; after Sunday
    month: rule("strong"),     // Tydzień: above the 1st of a month
    tasks: rule("quiet"),      // between the two Zadania columns
    blank: rule("quiet"),      // write-in lines on undated pages
  ),
  grid-dot: (size: dot-sizes.s, paint: black),                          // 0.3 mm, black (specimen B2/B18)
  // cover
  cover: (
    label: (font: fonts.small, size: sizes.tiny, weight: "bold", tracking: 2.5pt), // TYGODNIE
    title: (font: fonts.text, size: 28pt, weight: "light"),                        // grudzień
    year: (font: fonts.small, size: sizes.small, style: "italic"),                 // 2026
    rule: pen("strong"),
  ),
)
