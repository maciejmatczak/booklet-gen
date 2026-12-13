# recurring-weekly-a6-jott-insert

Recurring chores on a weekly horizon, Alastair method: write a chore with its interval (`odkurzanie 2w`), put a
dot where it is next due, cross it when done, then put the next dot one interval later. **One quarter per
page**, so a booklet travels with only the current quarter; the next quarter is a new booklet.

Its sibling for chores on a monthly horizon is [recurring-monthly-a6-jott-insert](../recurring-monthly-a6-jott-insert/README.md).
Both draw the same page, [/lib/components/recurring.typ](../../lib/components/recurring.typ); only the columns differ.

Format: `a6-jott-insert` (85 × 148.5, 5 mm punched corners). Working area 77 × 135 mm, on a **3 mm grid**
anchored at the spine. Mockup (true scale): https://claude.ai/artifact/F3FsmChHPpHDxENTE3xdoE

## The page

- **Weeks:** the quarter's Mondays, 13 or 14 columns of 3 mm (39 or 42 mm), on the spine side. Header: the month
  names, then the Monday dates. A week belongs to the quarter of its Monday.
- **Name field:** the chore and its interval (`co`, `ile`), from the outer edge to the first week: what is left,
  about 38 mm (35 mm with 14 weeks; the right page is 2 mm narrower, as its grid ends on a whole column).
  The build fails below 30 mm.
- **Rows:** 6 mm per chore (2 rows of the 3 mm grid): **21 chores per page**, 42 per spread.
- **Every page has its own chores**; each page carries the full header, so it reads on its own.
- **Look:** the modern style chosen on paper for recurring-weekly-monthly-a6-jott-insert: name field 4 % grey, no contour, tapering into
  the chore's axis (20 % grey, 0.2 pt), a black 0.24 mm dot per week, 20 % month lines between months.

Pages: cover, then the recurring pages from page 2 (pages 2|3 are a spread), page 4 (the back) too. No blank pages: the count
fills a multiple of 4.

## Options

`YEAR` and one of `quarter` or `month` are required. Other options are Typst inputs: `INPUTS="--input <name>=<value> …"`.

| Input     | Values   | Default | What it does |
|-----------|----------|---------|--------------|
| `quarter` | `1`–`4`  |         | The quarter of `YEAR`: its 13 or 14 weeks |
| `month`   | `1`–`12` |         | Instead of a quarter: only that month's 4 or 5 weeks (to start mid-quarter, e.g. December 2026). The name field gets the rest (≈ 60 mm) |
| `pages`   | number   | `3`     | Recurring pages after the cover, 21 chores each; rounded up so no page is blank: 3 (one folded sheet, 63 chores), 7 (one A4 sheet, 147) |

```bash
task preview YEAR=2027 INPUTS="--input quarter=1" -- recurring-weekly-a6-jott-insert
task print YEAR=2027 INPUTS="--input quarter=1" -- recurring-weekly-a6-jott-insert
task print YEAR=2026 INPUTS="--input month=12" -- recurring-weekly-a6-jott-insert
```

**Look:** the shared recurring look is `recurring-theme` + `recurring-layout` in
[/lib/components/recurring.typ](../../lib/components/recurring.typ) (it changes the monthly too). A look only for this
booklet goes in [style.typ](style.typ), with `merge`.

**Not checked on paper yet:** the 3 mm grid text (labels ≈ 5.9 pt, `grid-x-shares.fine` in lib/style.typ) and
the two-digit dates in 3 mm columns.

## How we got here

The first recurring booklet, [recurring-weekly-monthly-a6-jott-insert](../recurring-weekly-monthly-a6-jott-insert/README.md) (half a year per
spread, 3.55 mm), was printed and used: 18 chores per spread were too few, and the whole year didn't need to
travel. A quarter per page on a 3 mm grid gives 21 chores per page, and the monthly horizon moved to its own
booklet.
