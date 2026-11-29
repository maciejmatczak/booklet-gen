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
#import "/lib/components/day-list.typ": in-role, put, date-range, months-nom
#import "style.typ": layout, theme

#let fmt = a6-jott-insert
#let dated = sys.inputs.at("dated", default: "true")
#assert(dated in ("true", "false"), message: "dated must be true or false")
#let dated = dated == "true"
#let letters = ("P", "W", "Ś", "C", "P", "S", "N") // Monday first

// Mondays of the weeks that belong to a month: those whose Thursday is in it.
#let month-weeks(year, month) = {
  let first = datetime(year: year, month: month, day: 1)
  let monday = first - duration(days: first.weekday() - 1)
  range(6).map(k => monday + duration(days: 7 * k)).filter(m => {
    let thu = m + duration(days: 3)
    thu.month() == month and thu.year() == year
  })
}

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

// ==== one week ====

// monday: the week's Monday, or none for an undated page.
#let week-page(monday) = context {
  let s = layout.step
  let wb = current-work-box()
  let right-page = is-right()
  let n = calc.floor(wb.width / s + 1e-6)     // grid columns
  let rows = calc.floor(wb.height / s + 1e-6) // grid rows
  // grid anchored at the spine: right pages count from the left edge, left pages from the right
  let x(i) = if right-page { i * s } else { wb.width - (n - i) * s }
  let y(r) = r * s
  let days = if monday != none { range(7).map(i => monday + duration(days: i)) }

  // ---- rows, top to bottom ----
  let r-habits = layout.label-rows
  let r-habit-days = r-habits + layout.habit-head-rows
  let r-week-band = r-habit-days + 7
  let r-week = r-week-band + layout.section-rows
  let starts = ()
  let r = r-week
  for h in layout.day-rows { starts.push(r); r += h }
  let r-task-band = r
  let r-tasks = r-task-band + layout.section-rows
  assert(rows - r-tasks >= 2, message: "no room left for Zadania: " + str(rows - r-tasks) + " rows")
  let c-habits = layout.habit-label-cells
  assert(n - c-habits >= layout.min-habits,
    message: "only " + str(n - c-habits) + " habit columns; needs " + str(layout.min-habits))
  let c-label = layout.day-label-cells

  // ---- drawing ----
  let hl(x1, x2, yy, stroke) = place(top + left, dx: x1, dy: yy, line(length: x2 - x1, stroke: stroke))
  let vl(xx, y1, y2, stroke) = place(top + left, dx: xx, dy: y1, line(length: y2 - y1, angle: 90deg, stroke: stroke))
  let area(x1, y1, x2, y2, paint) = place(top + left, dx: x1, dy: y1,
    rect(width: x2 - x1, height: y2 - y1, fill: paint, stroke: none))
  let dot-d = theme.grid-dot.size
  let dot(xx, yy) = place(top + left, dx: xx - dot-d / 2, dy: yy - dot-d / 2,
    circle(radius: dot-d / 2, fill: theme.grid-dot.paint, stroke: none))
  // text on a grid row, sized from the grid (times the role's scale); all on the row's grid baseline
  let gtext(role, body, ..extra) = {
    let rl = role
    let k = rl.remove("scale", default: 1)
    in-role(rl, body, size: grid-size(s, rl.font) * k, ..extra)
  }
  let base(row, font) = y(row + 1) - grid-baseline-lift(s, font)
  let at-left(xx, row, role, body, ..extra) = put(xx, base(row, role.font), gtext(role, body, ..extra))
  let at-right(xx, row, role, body, ..extra) = put(xx, base(row, role.font), gtext(role, body, ..extra),
    width: wb.width, right: true)
  let at-centre(cx, row, role, body, ..extra) = place(top + left, dx: cx - wb.width / 2, dy: base(row, role.font),
    box(width: wb.width, align(center, gtext(role, body, ..extra))))
  let off(i) = if i >= 5 { theme.day-off } else { (:) }
  // heading band: tinted row under a 1 pt black rule
  let band(row) = {
    area(x(0), y(row), x(n), y(row + 1), theme.band-fill)
    hl(x(0), x(n), y(row), theme.band-rule)
  }
  let heading(row, name) = { band(row); at-centre((x(0) + x(n)) / 2, row, theme.heading, name) }

  block(width: 100%, height: 100%, {
    // ---- week label ----
    band(0)
    if days != none {
      at-left(x(0) + 0.4mm, 0, theme.week, "T" + monday.display("[week_number repr:iso padding:none]"))
      at-right(x(n) - 0.4mm, 0, theme.dates, date-range(days.first(), days.last()))
    } else {
      at-left(x(0) + 0.4mm, 0, theme.week, "T")
      hl(x(1), x(3), y(1) - 0.5mm, theme.rules.blank)
      hl(x(n - 10), x(n), y(1) - 0.5mm, theme.rules.blank)
    }

    // ---- habit table: header rows for the names, then one row a day ----
    let (t, h, e) = (r-habits, r-habit-days, r-habit-days + 7)
    for c in range(c-habits, n) {
      if calc.odd(c - c-habits) { area(x(c), y(t), x(c + 1), y(e), theme.column-fill) }
    }
    area(x(0), y(h + 5), x(c-habits), y(e), theme.day-off-fill)
    for c in range(c-habits + 1, n) { vl(x(c), y(t), y(e), theme.rules.column) }
    for row in range(h + 1, e) { hl(x(0), x(n), y(row), if row == h + 5 { theme.rules.weekend } else { theme.rules.day }) }
    vl(x(c-habits), y(t), y(e), theme.rules.label)
    hl(x(0), x(n), y(h), theme.rules.frame)
    place(top + left, dx: x(0), dy: y(t), rect(width: x(n) - x(0), height: y(e) - y(t), stroke: theme.rules.frame))
    for i in range(7) { at-centre((x(0) + x(c-habits)) / 2, h + i, theme.weekday, letters.at(i), ..off(i)) }

    // ---- Tydzień: date + letter, Mon–Fri 2 rows, Sat–Sun 4 ----
    heading(r-week-band, "Tydzień")
    area(x(0), y(starts.at(5)), x(c-label), y(r-task-band), theme.day-off-fill)
    for c in range(c-label + 1, n + 1) { // none on the label column's line
      for row in range(r-week + 1, r-task-band) { if row not in starts { dot(x(c), y(row)) } }
    }
    for (i, row) in starts.enumerate() {
      let st = if i == 0 or i == 5 { theme.rules.weekend } else { theme.rules.day }
      if days != none and i > 0 and days.at(i).day() == 1 { st = theme.rules.month }
      hl(x(0), x(n), y(row), st)
      if days != none {
        at-right(x(c-label - 1) - theme.number-inset, row, theme.day-number, str(days.at(i).day()), ..off(i))
      }
      at-centre((x(c-label - 1) + x(c-label)) / 2, row, theme.weekday, letters.at(i), ..off(i))
    }
    hl(x(0), x(n), y(r-task-band), theme.rules.weekend)
    vl(x(c-label), y(r-week), y(r-task-band), theme.rules.day)

    // ---- Zadania: two columns ----
    heading(r-task-band, "Zadania")
    hl(x(0), x(n), y(r-tasks), theme.rules.weekend)
    let mid = calc.floor(n / 2)
    for c in range(0, n + 1) {
      if c != mid { for row in range(r-tasks + 1, rows + 1) { dot(x(c), y(row)) } }
    }
    vl(x(mid), y(r-tasks), y(rows), theme.rules.tasks)
  })
}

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
  week-page(m)
}
