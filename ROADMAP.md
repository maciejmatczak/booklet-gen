# Roadmap

Small, agreed steps. Status: ✅ done · ⏭️ current · ⏸️ on hold · (blank) planned.

Two parts: **Booklets** (one section per booklet: what it is, its format, its steps) and **Foundation**
(what every booklet stands on: tools, physical formats, the style library, data, printing).

## Principles

- **Good enough tooling.** Use tools as they are; effort goes into booklet design, not infrastructure.
- **Small steps.** Discuss → agree → implement → commit.

## Decisions so far

- Stack: Typst (pinned via mise), tinymist preview, Taskfile, uv for Python.
- Printing: home duplex printer, A4 paper, sheets folded in half → page count always a multiple of 4.
- Page model: **true A6 (105 × 148.5), physical margins in Typst** (5 mm outside for the dead zone, 6.75 mm
  top/bottom for the dead zone and the cut gap, 5 mm inside for the spine). No bleed. Trimming optional. Print 4-up on A4, cut and stack.
  Working area 95 × 135 (minimum needed: 85 × 135). Binding: likely sewn. Printer is black only.
- Style = shared library of named options (`lib/style.typ`); booklets pick and apply. Booklet-only styles go in `booklets/<name>/style.typ`. Text font: Literata; handwriting role (`fonts.hand`): Caveat, for printed entries that should read as written in.
- Fonts: Geist, Geist Mono, Literata, Caveat (open licenses), downloaded by `task setup:fonts`, not committed.
- Long-term notes live in `docs/` (see `docs/printing.md`).
- Data: `data/public/` committed, `data/private/` gitignored.
- **One fixed format per booklet.** Size drives design decisions, so a booklet is not generated into several sizes.
  Small format changes (margins, dead zone, height) are absorbed by deriving values from the format; a new size is
  a new booklet that reuses (promoted) components and gets its own theme and print review. Booklets are named
  `<content>-<format>`, e.g. `calendar-a6-jott-insert`; formats are named by purpose and how they're made. The year is a setting, not part of the name.
- Components live in their booklet first and move to `lib/components/` when a second booklet needs them (README → Components).

---

# Booklets

| Booklet | What | Format | Status |
|---------|------|--------|--------|
| [recurring-weekly-a6-jott-insert](#recurring-weekly-a6-jott-insert) | Recurring chores, weekly: one quarter per page, 21 chores a page | `a6-jott-insert` | ⏭️ test print |
| [recurring-monthly-a6-jott-insert](#recurring-monthly-a6-jott-insert) | Recurring chores, monthly: the year on one page, 21 chores a page | `a6-jott-insert` | ⏭️ test print |
| [recurring-weekly-monthly-a6-jott-insert](#recurring-weekly-monthly-a6-jott-insert) | Recurring chores, Alastair method: weekly + monthly for 2027 | `a6-jott-insert` | ✅ printed, in the Jottbook; replaced by the two above (too few chores) |
| [calendar-a6-jott-insert](#calendar-a6-jott-insert) | Calendar 2027 as a day list to write in, next to a weekly planner | `a6-jott-insert` | ⏭️ test print |
| [calendar-a6-home](#calendar-a6-home) | The same calendar on home A6 (where it was first built) | `a6-home` | ⏸️ on hold |
| [weekly-a6-jott-tip-in](#weekly-a6-jott-tip-in) | Weekly planner as tip-ins: a leaf a week, the week on the front, notes on the back | `a6-jott-tip-in` | ⏭️ final print |
| [weekly-a6-jott-insert](#weekly-a6-jott-insert) | Weekly planner, one week per page, a month per insert: habits, the week, tasks | `a6-jott-insert` | ⏸️ on hold (the tip-in goes first) |

## recurring-weekly-a6-jott-insert

Recurring chores, weekly: one quarter per page (13–14 weeks × 3 mm) beside the names, 6 mm rows,
21 chores per page; a booklet per quarter. Its sibling **recurring-monthly-a6-jott-insert**: the year on one page
(12 months × 3 mm). Both draw `/lib/components/recurring.typ` (promoted from recurring-weekly-monthly-a6-jott-insert). Decisions:
[weekly README](booklets/recurring-weekly-a6-jott-insert/README.md), [monthly README](booklets/recurring-monthly-a6-jott-insert/README.md).

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| RW1 | Design (mockup): a quarter per page on a 3 mm grid, name field takes the rest, 6 mm rows; monthly as its own booklet, the year on one page | ✅ |
| RW2 | Shared `lib/components/recurring.typ` (dates, drawing, `recurring-page`, cover, `recurring-layout` + `recurring-theme`); recurring-weekly-monthly-a6-jott-insert uses it, pixel-identical. Booklets `recurring-weekly-` (`quarter`, `pages`) and `recurring-monthly-a6-jott-insert` (`pages`); library grid step `fine` 3 mm | ✅ |
| RW3 | Period options: weekly `quarter` or `month` (December 2026); monthly `month` + `months` (December run: December 2026 – January 2027); titles "2027 – kw. I", cover year big | ✅ |
| RW4 | Test print: 3 mm grid text and two-digit dates, 6 mm rows for handwriting | ⏭️ |
| RW5 | Print December 2026, then Q1 2027; in the Jottbook | |

## recurring-weekly-monthly-a6-jott-insert

Recurring chores: write a chore with its interval, dot where it's next due, cross it when done.
Weekly (half a year per spread) and monthly (the year on one spread).
Design and decisions: [booklets/recurring-weekly-monthly-a6-jott-insert/README.md](booklets/recurring-weekly-monthly-a6-jott-insert/README.md).

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| R1 | Design (studio mockups): Alastair-style, weekly (half a year per spread) + monthly (year per spread); styles classic / classic-lines / modern by role | ✅ |
| R2 | Booklet + calibration sheet (`calibrate=true`); print order `order=reading` for uncut test sheets; variants to their own files (`task print:variants`); print marks: fold and trim ticks at both ends of each half, no horizontal trim ticks | ✅ |
| R3 | Modern chosen on paper: name field 4 % fill, no contour; axis 20 % 0.2 pt to the spine edge; dot 0.24 mm black; month line 20 % 0.2 pt | ✅ |
| R4 | Print test again; validate the vertical offset (one page came out shorter): imposition measured exact (all halves 6.7 / 6.8 mm, cut at 148.5); printer recalibrated, booklet prints correctly. Modern is the default style | ✅ |
| R5 | Final print (modern, 2027), cut, folded, in the Jottbook | ✅ |

## calendar-a6-jott-insert

Calendar 2027, calendar only (the planning is weekly, in another booklet): a day list on the 3.55 mm grid, a date
box and four rows a day, weekends and holidays marked, week numbers, holidays and observances, family birthdays
and name days printed in handwriting. Options: [booklets/calendar-a6-jott-insert/README.md](booklets/calendar-a6-jott-insert/README.md).

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| RW1 | Design (mockups): calendar-only month spreads compared (week grid, weeks as columns, day lists, future log) → day list, 5 mm (2 rows a day) or 3.55 mm (4 rows a day) | ✅ |
| RW2 | First build, on home A6 (`calendar-a6-home`): day list on the library grid, `grid` / `paging` inputs (rolling or by month); holidays + observances from `day-info`, birthdays + name days from `day-family` in Caveat | ✅ |
| RW3 | On the Jottbook insert: `calendar-a6-jott-insert`; the day list promoted to `lib/components/day-list.typ`; title 12 pt to fit 77 mm (the build fails if a title doesn't fit); date box 2 × 1, notes on the right on grid rows (week · month on one line, holidays from the top, people from the bottom), text sized from the grid; one `theme` by role in `style.typ`; 3.55 mm only (5 mm: notes not implemented) | ✅ |
| RW4 | Style on paper, calibration sheet (`calibrate=true`, made-up days with every annotation case): day-off fill 4 % (from 12 %; ladders 3–12 %, then 1–4 %); notes (markings, holidays, people + icons) 85 % ink; rules and dots from the specimen (F3.11) | ✅ |
| RW5 | Test print the whole booklet: cut, trim, punch, fold, put it in the Jottbook; review on real days (label crowding, text on the grid, page titles) | ⏭️ |
| C6 | Final print and bind | |

Later: notes on the 5 mm grid; the year as an input once 2028 data exists.

## calendar-a6-home

The calendar's first build (C2), on home A6 (105 × 148.5, no trimming). It shares the day list with
`calendar-a6-jott-insert` but keeps its own theme, which doesn't have the C4 choices (fill, note ink) yet.
On hold while the Jottbook calendar is finished.

## weekly-a6-jott-tip-in

The weekly planner as Jottbook tip-ins: each week is one leaf, glued in as the week starts, between your own
dated notes, so one bookmark always marks now. Front: the week page (as the insert, 22 columns: 21 habits).
Back: notes for the same week (week label, **Notatki**, dots). Both weeklies draw the same week page from
`lib/components/week.typ` with the shared style (`week-layout`, `week-theme`). Two-side proposals: [artifact](https://claude.ai/artifact/1cG64WLK7Hauw6dziiGdmT)
(E chosen to test; prompts such as "one change this week" parked until researched).

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| T1 | Design: two sides of a leaf compared (B tasks on the back, C habits as rows, D split on Thursday, E notes on the back, F one change this week) → E | ✅ |
| T2 | Week page promoted to `lib/components/week.typ` (blocks, pages, dates, shared `week-layout` + `week-theme`; booklets `merge` their own looks); insert unchanged (pixel-compared). Shared style: 1 pt rule under the week label; Tydzień day lines `regular`, weekend lines `strong`, the 1st of a month black. Booklet: inputs `YEAR` + `week` (ISO), `weeks` (default 4: one A4 sheet), `dated=false`. Options: [README](booklets/weekly-a6-jott-tip-in/README.md) | ✅ |
| T3 | Test print one sheet (4 weeks): cut, flap, glue in week by week; review the new rules, band tint, habit header, Zadania size. Printed 2026-12-13: all fits | ✅ |
| T4 | Final print | ⏭️ |

## weekly-a6-jott-insert

A weekly planner, one week per page on the 3.55 mm grid. A month of weeks makes one insert: it goes into the Jottbook
for the month and comes out after. Dated by default (the first Monday is an input) or undated. Page, top to bottom (38 rows):
week label (week number, date range) · habit tracker (≥ 16 habits as columns, faded alternate columns, 3-row header,
one row a day with capital weekday letters P W Ś C P S N, rule before the weekend) · **Tydzień** (date + weekday letter,
Mon–Fri 2 rows, Sat–Sun 4 rows, dots to write on) · **Zadania** (two columns). The three heading rows are tinted bands
under a 1 pt black rule, names centred. Mockup: [artifact](https://claude.ai/artifact/Lf3R72zoBxQuz5c3som6Ru).

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| W1 | Design (mockups): baseline page; section splits compared (edge strip, legend, ribbon, black bands, hanging tabs, then double rule, tinted band, black pill) → ribbon layout with tinted heading bands | ✅ |
| W2 | Build `booklets/weekly-a6-jott-insert/`: the page in Typst on the library grid and rule levels, one `theme` + `layout` by role in `style.typ`; cover with month and year; inputs `YEAR` + `month` (a week belongs to the month of its Thursday: 4–5 weeks, 8 pages), `dated=false` (write-in lines), `weeks` (undated); build fails below 16 habit columns. Options: [README](booklets/weekly-a6-jott-insert/README.md) | ✅ |
| W3 | Calibration sheet (`calibrate=true`): heading band tint (8 % on screen; ladder around it), habit column fade (4 %), black heading rule | ⏭️ |
| W4 | Test print a month: cut, trim, punch, fold, use it for a week; review habit header writing room, Zadania size | |
| W5 | Final print | |

Later: the right-hand page as a different page (not decided; for now every page is a week).

---

# Foundation

## F1 — Tooling

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| F1.1 | Folder layout, `.gitignore`, `README.md`                      | ✅ |
| F1.2 | Tooling: mise + `mise.toml` (typst, tinymist, task, uv)       | ✅ |
| F1.3 | Preview loop: `Taskfile.yml` + throwaway `booklets/hello/`    | ✅ |
| F1.4 | First commit, pushed to GitHub                                | ✅ |
| F1.5 | `task setup` (`setup:tools`, `setup:python`, `setup:fonts`): pinned Geist, Geist Mono, Literata downloaded into gitignored `fonts/` | ✅ |

## F2 — Physical formats

| #   | Step                                                                                   | Status |
|-----|----------------------------------------------------------------------------------------|--------|
| F2.1 | Discussion: home print mechanics — A4 duplex, fold, A5 vs A6, page order, multiple of 4 | ✅ |
| F2.2 | Discussion: page model → true A6 with physical margins (option C), see `docs/printing.md` | ✅ |
| F2.3 | `lib/formats.typ` (`a6-home`) + docs diagrams + `booklets/format-test`                  | ✅ |
| F2.4 | Print `format-test`: dead zone ≈ 4 mm sides, ≈ 2.5 mm bottom (inside our 5 / 6.75 mm margins, no change); found 3 mm vertical duplex offset → F5.3 | ✅ |
| F2.5 | Format `a6-jott-insert` (85 × 148.5, 5 mm punched corners, outer margin 3 mm) + specimen `format-test-a6-jott-insert` (trim rulers, punch outline, fit checklist) | ✅ |
| F2.6 | Print, trim, punch, fold, test-fit in the Jottbook: fits, proven by recurring-weekly-monthly-a6-jott-insert (R5), no width / margin changes | ✅ |
| F2.7 | Format `a6-jott-tip-in`: a leaf glued into the Jottbook by an 8 mm flap folded under it (fold = hinge), 88 × 148.5 (the middle page is 90 from the sewing, fold ≈ 2 mm off the gutter); layout `tip-in-a4` (4 leaves per A4, fronts left, backs right, fore-edges at the middle cut) + specimen `format-test-a6-jott-tip-in` | ✅ |
| F2.8 | Print, cut, punch, fold the flap, tape into the Jottbook (middle and front): fit, hinge, duplex. **Fits** (2026-12-11, second print: leaf 88 mm, flap 8 mm). First print: scaled to 97 % (SumatraPDF `PrintScale` shrink → `none`); fold ticks read as cut ticks, so the flap (then 17 mm, unmarked) was cut off → flap 8 mm with labelled marks (solid `cut`, dashed `fold`), `HINGE` label dropped | ✅ |

## F3 — Style library

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| F3.1 | `lib/template.typ`: format → page + mirrored margins, pad to multiple of 4, `is-right()` / `current-work-box()` | ✅ |
| F3.2 | `lib/style.typ` (black-only library): font roles (Literata / Literata 7pt), named sizes, line weights + dashes (`pen`), grid steps (5, 3.55), dot sizes, `dots`/`lines`/`squares` utilities | ✅ |
| F3.3 | `lib/lib.typ`: single entry point                                                      | ✅ |
| F3.4 | `format-test` → 12-page print specimen: grid kinds/steps, dot sizes, lines/dashes/grey, tables, fonts, text on grid rows, spread across the fold | ✅ |
| F3.5 | After printing the specimen: per-grid base text sizes (+ role sizes derived from them), grey yes/no | grey: no (F3.7); rest → F3.9 |
| F3.6 | Specimen split: physical checks stay in `format-test-a6-jott-insert` (checklist + page order, spine, fold), `format-test-a6-home` dropped; style choices move to `style-specimen-a4`, one A4 sheet per decision (A write-on grid, B dots, C lines, D squares, E line weights, F faint tables, G fonts, H text on grid rows), every sample with a tick box, code and values; `greys` + `ink()` in `lib/style.typ`, `pen(…, grey:)` | ✅ |
| F3.7 | First print of `style-specimen-a4`: grid dots 0.3 mm black (B2/B18, set in both calendar themes); grey looks checkered at every level → lightness from weight and size (provisional: printed from a browser, see F3.8; retest B, C, D, F from SumatraPDF); small text in Literata (`fonts.small`), not Literata 7pt; hairline vs thin hardly differ, F showed 2 levels not 3 → sheet E redone as a weight ladder in printer dots (neighbours, three-level scales) | ✅ |
| F3.8 | Sheet E, first print: 1–4 dots (≤ 0.5 pt) looked the same. Cause: the print path, a browser rasterising the PDF. Printing from SumatraPDF fixes it (`docs/printing.md` → How to print) | ✅ |
| F3.9 | Finish style calibration: one sheet at a time, until every choice is on paper and in code. A grid kind + step · C/D line and square grid style · E three-level weight scale → `weights` · F table hierarchy (reprint with new weights) · G sizes and styles · H x-height share → `grid-x-share`. Print from SumatraPDF (F3.8). Results: F3.10 | ✅ |
| F3.10 | Calibration from SumatraPDF (2026-11-29): B2/B18 confirmed (0.3 mm black dots) · grid lines C3/C15, D3/D15 → `grid-line` = hairline 0.25 pt at 50 % (grey pattern is the lesser evil; 35 % prints uneven) · rule levels E1 · E2 · E4 → `rule-weights` quiet 0.12 / regular 0.24 / strong 0.48 pt, used by both calendars · rules at 50 % grey (F6, `rule-grey`) · grid text x-height share per step: 5 mm 0.24, 3.55 mm 0.32 (H1/H4, H9/H12, `grid-x-shares`) · grid text baseline ⅔ of the descender above the row (H3/H11, `grid-baseline-share`) · fonts (G) settled as they are: Literata text and small, Caveat hand, named sizes unchanged | ✅ |

## F4 — Data: Polish calendar days

Python only for knowledge Typst doesn't have; days, weeks, months and grids are computed in Typst (`datetime`).
Range: 2026-12-01 → 2028-01-31 (the 2027 booklets plus one month either side). All names in Polish.

Output, one entry per day in the range (committed, so builds don't need Python):

```json
"2027-02-14": { "holidays": [], "observances": ["Walentynki"] }
```

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| F4.1 | Python skeleton: root `pyproject.toml` (not a package, `package = false`), `.python-version`, `uv.lock`; dependency `holidays`. `task setup:python` picks it up | ✅ |
| F4.2 | `tools/calendar_pl.py --from 2026-12-01 --to 2028-01-31` → `data/public/calendar-pl-2027.json`. **holidays**: days off from the `holidays` library (`PL`, Polish names). **observances**: our own rule list — fixed (Dzień Babci, Dzień Dziadka, Walentynki, Dzień Kobiet, Prima Aprilis, Dzień Matki, Dzień Dziecka, Dzień Ojca, Halloween, Andrzejki, Mikołajki), Easter-relative (Tłusty Czwartek, Ostatki, Popielec, Niedziela Palmowa, Wielki Czwartek, Wielki Piątek, Wielka Sobota), clock changes (last Sunday of March / October) | ✅ |
| F4.3 | `task data`: runs the generator, skipped when up to date (Taskfile `sources` / `generates`) | ✅ |
| F4.4 | `lib/data.typ`: `calendar-pl`, `day-key(d)`, `day-info(d)`; used by the calendars | ✅ |
| F4.5 | Private family calendar: Google Calendar export (manual, safest) saved as `data/private/family_calendar.ics` → `tools/calendar_private.py` → `family_calendar.json` (gitignored), birthdays + name days only; `task data:private`, empty days without the `.ics`; `day-family(d)` in `lib/data.typ` | ✅ |
| F4.6 | Time is explicit: dated booklets require `YEAR` (calendars, recurring), data per year (`task data YEAR=…` → `calendar-pl-<year>.json`, `family_calendar-<year>.json`, Dec of the year before → Jan of the year after), loaded with `calendar-data(year)`; missing year, file or day stops the build; output files carry the year (`calendar-2027-a6-jott-insert.pdf`) | ✅ |

General name days (imieniny): skipped. There's no open dataset, and full lists are too long for an A6 day cell.
Family name days come from F4.5.

## F5 — Printing and imposition

| #   | Step                                                          | Status |
|-----|---------------------------------------------------------------|--------|
| F5.1 | Typst-level imposition (`lib/impose.typ`), cut and stack, 4 pages per A4 side (chosen over pdfjam: no TeX, geometry from the format) | ✅ (done early, needed for F2.4) |
| F5.2 | `task print -- <booklet>` → `build/<booklet>-print.pdf`, page count read from the template | ✅ |
| F5.3 | Duplex offset (back printed 3 mm higher): measured with `task calibration`, **fixed in the printer** (maintenance 45, Y Adjust DX = −30); `back-shift` back to 0 mm. Remaining skew ≈ ±0.5 mm, mechanical, accepted | ✅ |
| F5.4 | Imposition described by data: formats are static values naming their layout (`cut-stack-a4`: A4, 2 × 2, cut-stack, pages against the fold); pages narrower than their cell get crop ticks in the waste; `task print` imposes with the booklet's own format (published as `<booklet-format>`). `a6-home` output unchanged (pixel-compared) | ✅ |

## Later / open

- CI that builds every booklet.
