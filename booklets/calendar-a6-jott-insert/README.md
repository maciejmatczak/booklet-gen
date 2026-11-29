# calendar-a6-jott-insert

A calendar for one year (`YEAR`, required) as a day list to write in: every day is a date box and four rows of dot grid. Weekends and
public holidays have a light grey (4 %) date column. Secondary notes sit on the right, one grid row each: the week
number (T1, T2, …) on top, then the month name and holidays; birthdays (cake) and name days (tulip) at the
bottom, in handwriting, from the private family calendar.

Format: `a6-jott-insert: insert for a Leuchtturm1917 Jottbook Pocket A6 (85 × 148.5, 5 mm punched corners)`. Working area 77 × 135 mm; page titles at 12 pt.

## Options

**Year (required):** `YEAR=2027`. The booklet covers 1 January – 31 December of that year; its data must exist
(`task data YEAR=2027`, see below). Output files carry it: `build/calendar-2027-a6-jott-insert.pdf`.

Other options are Typst inputs: `INPUTS="--input <name>=<value> …"`.

| Input    | Values                  | Default   | What it does                                                                 |
|----------|-------------------------|-----------|------------------------------------------------------------------------------|
| `grid`   | `3.55mm`                | ✓         | 3.55 mm dot grid (Hobonichi Weeks); a day is 4 rows: write over 2 rows a line (9 days a page) |
|          | `5mm`                   |           | 5 mm dot grid, 2 rows a day (12 days a page). **Not implemented yet**: the build stops |
| `paging` | `rolling`               | ✓         | Days just continue from page to page                                         |
|          | `month`                 |           | Each month starts a new spread (a spare page fills odd months)               |
| `month`  | `1`–`12`                |           | Only that month of `YEAR`, e.g. `YEAR=2026 INPUTS="--input month=12"` for December 2026 (default: the whole year) |
| `calibrate` | `true`               |           | Instead of the calendar: a calibration sheet for the day-off fill ([calibration.typ](calibration.typ)); print with `order=reading` |

Pages: `3.55mm` 44 rolling / 52 by month; one month alone 8.

```bash
task data YEAR=2027      # holidays + family dates for the year (once per year, or after a new export)
task preview YEAR=2027 -- calendar-a6-jott-insert
task preview YEAR=2027 INPUTS="--input paging=month" -- calendar-a6-jott-insert
task print YEAR=2027 -- calendar-a6-jott-insert
task print YEAR=2027 INPUTS="--input calibrate=true --input order=reading" -- calendar-a6-jott-insert
```

**Look:** every style choice (fonts, sizes, weights, lines, fills, grey levels) is one `theme` in
[style.typ](style.typ), named by role. The values per grid are the presets in the same file; the pieces are in
[/lib/components/day-list.typ](../../lib/components/day-list.typ).
