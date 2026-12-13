# booklet-gen

Exploration of printable booklet templates built with Typst.

## Getting started

```bash
mise install   # pinned tools: typst, tinymist, task, uv (see mise.toml)
task setup     # everything else: Python env, fonts; safe to re-run
task data YEAR=2027                              # data for a year: holidays + family dates
task preview YEAR=2027 -- calendar-a6-jott-insert
```

## What we print: the index

Every run we print is a named task in [prints.yml](prints.yml): `task <booklet>:<period>` makes its
print-ready A4 file. `task --list` shows them all.

```bash
task recurring-weekly-a6-jott-insert:2027-q1
task weekly-a6-jott-tip-in:2026-w51
```

Periods: `2027` a year, `2026-12` a month, `2027-q1` a quarter, `2026-12..2027-01` a run of months, `2026-w51` from an
ISO week, `undated`, `calibration`. Planning a new run: add an entry (and keep it, it records how to reprint).

## Layout

| Path            | Purpose                                                        |
|-----------------|----------------------------------------------------------------|
| `lib/`          | Shared Typst library: formats, template, style, data (`lib.typ` imports all) |
| `lib/components/` | Reusable design components                                   |
| `booklets/`     | Concrete booklets — one folder each, fixed physical format     |
| `data/public/`  | Generated data per year, committed (`calendar-pl-<year>.json`: Polish holidays + observances) |
| `data/private/` | Personal data, gitignored: `family_calendar.ics` (Google Calendar export) → `family_calendar-<year>.json` |
| `tools/`        | Python helpers that generate data                              |
| `fonts/`        | Fonts, downloaded by `task setup:fonts` (gitignored)           |
| `build/`        | Output (PDF/PNG), gitignored, safe to delete                   |
| `calibration/`  | Printer calibration sheets (`task calibration`)                 |
| `docs/`         | Long-term notes: printing, formats, decisions                  |

## Conventions

### Components

| Where                               | What                                                            |
|-------------------------------------|-----------------------------------------------------------------|
| `booklets/<name>/components.typ`    | The booklet's own pieces. **Default: start here.** (Grows into a `components/` folder if needed.) |
| `booklets/<name>/style.typ`         | The booklet's own styles, on top of `lib/style.typ`.             |
| `lib/components/`                   | Shared pieces, **only once a second booklet needs one** (promote on second use). |

`lib/style.typ` holds primitives (line weights, dashes, dot sizes, grid steps, font roles, grid fills);
components are composed, meaningful pieces built from them (week table, month calendar, …).

### Naming

Formats (`lib/formats.typ`) are named by purpose and how they're made: `a6-home` (A6 with home equipment),
`a6-jott-insert` (an insert for a Jottbook), `a6-jott-tip-in` (a leaf glued into a Jottbook). Their values are static, with a comment saying where each number comes from.

Booklets are named `<content>-<format>`, with the full format name: `calendar-a6-home`,
`format-test-a6-jott-insert`. `style-specimen-a4` is plain A4 sheets (no format, no imposition). Each booklet has one fixed format (size drives design); another format is a new booklet
reusing the same components. Lowercase, hyphens. Settings such as the year or a layout variant are inputs, not names.

### General

- Booklet choices come in as Typst inputs (`sys.inputs`, with defaults in `main.typ`); each booklet's
  `README.md` lists its options:
  `task build YEAR=2027 INPUTS="--input paging=month" -- calendar-a6-jott-insert`.
- **Time is explicit.** Dated booklets require the year (`YEAR=2027`, Typst `--input year=2027`, read with
  `year-input()`); their data is generated per year (`task data YEAR=2027`) and loaded with `calendar-data(year)`
  from `lib/data.typ`. Nothing defaults to a year; a missing year, file or day stops the build. Output files carry the year.
  The inputs become part of the output name, so variants don't overwrite each other:
  `build/calendar-a6-home-grid-3.55mm.pdf`. A booklet can list its variants in `booklets/<name>/variants`
  (one INPUTS line each); `task print:variants -- <name>` prints them all.
- Typst is always run with the repo root as `--root`, so imports use
  root-relative paths: `#import "/lib/lib.typ": *`, `json("/data/public/…")`.
- Printing target: home duplex printer, A4 paper, folded booklets
  (page count is always a multiple of 4). Default page size A6.
  See [docs/printing.md](docs/printing.md).
