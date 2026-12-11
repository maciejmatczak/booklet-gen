# weekly-a6-jott-insert

A weekly planner, one week per page on the 3.55 mm grid. One insert holds a month of weeks: it goes into the
Jottbook for the month and comes out after. Page 1 is the cover (month and year); the weeks follow.

Format: `a6-jott-insert` (85 × 148.5, 5 mm punched corners). Working area 77 × 135 mm: 21 × 38 grid cells.

## The page

Top to bottom, in grid rows:

| Rows | What |
|------|------|
| 1  | Week label: week number (T49) left, date range right |
| 3  | Habit header: write the habit names here |
| 7  | Habit rows, one a day: capital weekday letter (P W Ś C P S N), 20 habit columns, every other one faded |
| 1  | **Tydzień** |
| 18 | The week: date right-aligned in the left cell, letter centred in the right cell; Mon–Fri 2 rows, Sat–Sun 4 |
| 1  | **Zadania** |
| 7  | Tasks, two columns |

The three heading rows are tinted bands under a 1 pt black rule, names centred; a 1 pt rule also runs under the
week label. In Tydzień the days are split by `regular` rules and the weekend by `strong` ones; a black rule marks
the 1st of a month inside a week. The weekend gets a light date column and bold labels, as in the calendar.

## Options

Typst inputs: `INPUTS="--input <name>=<value> …"`.

| Input   | Values         | Default | What it does |
|---------|----------------|---------|--------------|
| `month` | `1`–`12`       |         | Dated: the weeks of that month of `YEAR` (required when dated). A week belongs to the month that holds its Thursday (as ISO week numbers), so every week is in exactly one insert: 4 or 5 weeks, 8 pages |
| `dated` | `true`         | ✓       | Dates, week numbers, month on the cover |
|         | `false`        |         | Undated: write-in lines for the week and the month; `YEAR` and `month` not needed |
| `weeks` | number         | `5`     | Undated only: how many week pages |

```bash
task preview YEAR=2026 INPUTS="--input month=12" -- weekly-a6-jott-insert
task print YEAR=2026 INPUTS="--input month=12" -- weekly-a6-jott-insert
task print INPUTS="--input dated=false" -- weekly-a6-jott-insert
```

**Look:** the page is [/lib/components/week.typ](../../lib/components/week.typ), shared with
[weekly-a6-jott-tip-in](../weekly-a6-jott-tip-in/README.md). Its shared style (`week-theme`, `week-layout`) is
there; [style.typ](style.typ) adds only this booklet's own, the cover. The build fails if fewer than 16 habit columns fit or Zadania has no room.
Holidays aren't marked (no calendar data needed); only Saturday and Sunday count as the weekend.
