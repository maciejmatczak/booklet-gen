# weekly-a6-jott-tip-in

The weekly planner as Jottbook tip-ins: one leaf a week, glued in as the week starts (see the format
`a6-jott-tip-in` in [docs/printing.md](../../docs/printing.md#tip-in-leaves-jottbook-tip-in)). The weeks sit between
your own dated notes, so one bookmark always marks now.

Format: `a6-jott-tip-in` (88 × 148.5 leaf + 8 mm flap). Working area 80 × 135 mm: 22 × 38 grid cells.

## The leaf

- **Front (odd page): the week.** The same page as [weekly-a6-jott-insert](../weekly-a6-jott-insert/README.md#the-page),
  22 columns wide: 21 habits.
- **Back (even page): notes** for the same week: the week label, a **Notatki** band, dots. Turned over, it lies
  beside the page the leaf is glued to.

The page itself is [/lib/components/week.typ](../../lib/components/week.typ), shared with the insert.

## Options

`YEAR` is required when dated. Other options are Typst inputs: `INPUTS="--input <name>=<value> …"`.

| Input   | Values         | Default | What it does |
|---------|----------------|---------|--------------|
| `week`  | `1`–`53`       |         | Dated: the ISO week of `YEAR` to start with (required when dated). Weeks continue into the next year |
| `weeks` | number         | `4`     | How many weeks (leaves). 4 fill one A4 sheet |
| `dated` | `true`         | ✓       | Dates and week numbers |
|         | `false`        |         | Undated: write-in lines for the week; `YEAR` and `week` not needed |

```bash
task preview YEAR=2026 INPUTS="--input week=51" -- weekly-a6-jott-tip-in
task print YEAR=2026 INPUTS="--input week=51" -- weekly-a6-jott-tip-in
task print INPUTS="--input dated=false" -- weekly-a6-jott-tip-in
```

**Look:** the shared week look is `week-theme` + `week-layout` in [/lib/components/week.typ](../../lib/components/week.typ)
(it changes the insert too). A look only for this booklet goes in [style.typ](style.typ), with `merge`.
