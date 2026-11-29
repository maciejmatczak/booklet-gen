// Time-dependent inputs: the booklet year and the generated data for it (task data YEAR=… → data/).
// Background: tools/calendar_pl.py, tools/calendar_private.py.
// Typst can't parse date strings, so lookups go datetime → key, never back.

// The year of a dated booklet, required: task build YEAR=2027 -- <booklet> (→ --input year=2027).
#let year-input() = {
  let y = sys.inputs.at("year", default: none)
  if y == none { panic("this booklet is dated: pass the year, e.g. task build YEAR=2027 -- <booklet>") }
  int(y)
}

// datetime → "YYYY-MM-DD"
#let day-key(d) = d.display("[year]-[month]-[day]")

// Day facts for a booklet year, from data/public/calendar-pl-<year>.json (Polish days off and
// recognizable days) and data/private/family_calendar-<year>.json (birthdays, name days).
// Both cover 1 December of the year before to 31 January of the year after.
// A missing file stops the build (Typst: file not found → run task data YEAR=<year>);
// a day outside the files' range stops it too, so a calendar never prints silently empty days.
//   info(d)   → (holidays: (..), observances: (..))
//   family(d) → (birthdays: (..), namedays: (..))
#let calendar-data(year) = {
  let pl = json("/data/public/calendar-pl-" + str(year) + ".json")
  let family = json("/data/private/family_calendar-" + str(year) + ".json")
  let at(table, what, d) = {
    let k = day-key(d)
    if k not in table { panic(what + " has no " + k + ": run task data YEAR=" + str(d.year())) }
    table.at(k)
  }
  (
    info: d => at(pl, "calendar-pl-" + str(year) + ".json", d),
    family: d => at(family, "family_calendar-" + str(year) + ".json", d),
  )
}
