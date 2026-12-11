// Weekly planner for the Jottbook insert: one week per page, a month of weeks per insert.
//
// Choices (all options: README.md in this folder), from the command line:
//   task build YEAR=2026 INPUTS="--input month=12" -- weekly-a6-jott-insert     (dated: the weeks of December 2026)
//   task build INPUTS="--input dated=false" -- weekly-a6-jott-insert            (undated, 5 weeks)
//   month:  1–12, required when dated. A week belongs to the month that holds its Thursday (as ISO week numbers),
//           so every week is in exactly one insert: 4 or 5 weeks
//   dated:  true (default) | false → no dates, write-in lines instead
//   weeks:  undated only: number of week pages (default 5)
// Page 1 is the cover; the weeks follow, one per page. The template pads to a multiple of 4 with blank pages.
#import "/lib/lib.typ": *
#import "/lib/components/day-list.typ": in-role, months-nom
#import "/lib/components/week.typ": week-page, month-weeks
#import "style.typ": layout, theme

#let fmt = a6-jott-insert
#let dated = sys.inputs.at("dated", default: "true")
#assert(dated in ("true", "false"), message: "dated must be true or false")
#let dated = dated == "true"
#let month-input = sys.inputs.at("month", default: none)
#let (year, month) = if dated {
  assert(month-input != none, message: "dated: pass the month, e.g. task build YEAR=2026 INPUTS=\"--input month=12\" -- weekly-a6-jott-insert (or --input dated=false)")
  let m = int(month-input)
  assert(m in range(1, 13), message: "month must be 1–12")
  (year-input(), m)
} else { (none, none) }
#let mondays = if dated { month-weeks(year, month) } else {
  range(int(sys.inputs.at("weeks", default: "5"))).map(_ => none)
}

// The week page itself: /lib/components/week.typ (shared with weekly-a6-jott-tip-in).

// ==== cover ====

#let cover() = {
  let c = theme.cover
  let t(role, body) = align(center, in-role(role, body, baseline: false))
  place(horizon + center, dy: -10mm, stack(dir: ttb, spacing: 0pt,
    t(c.label, upper("tygodnie")), v(4mm),
    if dated { t(c.title, months-nom.at(month - 1)) } else { align(center, line(length: 40mm, stroke: theme.rules.blank)) },
    v(3mm), align(center, line(length: 12mm, stroke: c.rule)), v(3.5mm),
    if dated { t(c.year, str(year)) },
  ))
}

#show: booklet.with(format: fmt)

#cover()
#for m in mondays {
  pagebreak()
  week-page(m, layout: layout, theme: theme)
}
