# recurring-monthly-a6-jott-insert

Recurring chores on a monthly horizon, Alastair method: write a chore with its interval (`filtr 3m`), put a dot
in the month it is next due, cross it when done, then put the next dot one interval later. **A year of months on
one page**: a calendar year, or any run of months from any month (December 2026 – January 2027).

Its sibling for chores on a weekly horizon is [recurring-weekly-a6-jott-insert](../recurring-weekly-a6-jott-insert/README.md).
Both draw the same page, [/lib/components/recurring.typ](../../lib/components/recurring.typ); only the columns differ.

Format: `a6-jott-insert` (85 × 148.5, 5 mm punched corners). Working area 77 × 135 mm, on a **3 mm grid**
anchored at the spine. Mockup (true scale): https://claude.ai/artifact/F3FsmChHPpHDxENTE3xdoE

## The page

- **Months:** 12 columns of 3 mm (36 mm; 13 months 39 mm), on the spine side. Header: the quarters (Q1–Q4), then the month
  numbers 1–12. Quarter lines between the quarters.
- **Name field:** the chore and its interval (`co`, `ile`), what is left: about 41 mm (39 mm on the right page).
- **Rows:** 6 mm per chore: **21 chores per page**, 42 per spread. Every page has its own chores.
- **Look:** the same as the weekly (the modern style chosen on paper).

Pages: cover, then the recurring pages from page 2 (pages 2|3 are a spread), page 4 (the back) too. No blank pages: the count
fills a multiple of 4.

## Options

`YEAR` is required. Other options are Typst inputs: `INPUTS="--input <name>=<value> …"`.

| Input   | Values | Default | What it does |
|---------|--------|---------|--------------|
| `month`  | `1`–`12` | `1`     | The first month |
| `months` | number   | `12`    | How many months, running on into the next year; up to 14 fit (3 mm each) |
| `pages`  | number   | `3`     | Recurring pages after the cover, 21 chores each; rounded up so no page is blank: 3 (63 chores), 7 (one A4 sheet) |

```bash
task preview YEAR=2027 -- recurring-monthly-a6-jott-insert
task print YEAR=2027 -- recurring-monthly-a6-jott-insert
task print YEAR=2026 INPUTS="--input month=12 --input months=2" -- recurring-monthly-a6-jott-insert    # Dec 2026 – Jan 2027
```

**Look:** shared with the weekly: `recurring-theme` + `recurring-layout` in
[/lib/components/recurring.typ](../../lib/components/recurring.typ). A look only for this booklet goes in
[style.typ](style.typ), with `merge`.
