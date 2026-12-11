// Week pages on the 3.55 mm grid: the weekly planner's blocks, for every weekly booklet.
// Used by weekly-a6-jott-insert (a month of weeks, one per page) and weekly-a6-jott-tip-in (a leaf a
// week: the week on the front, notes on the back).
//
// Three layers, kept apart:
//   dates           which weeks (month-weeks, iso-week-monday); no drawing
//   blocks          one piece of a page on a week grid: week label (+ label-rule), heading band, habit table,
//                   days (Tydzień), tasks (Zadania), dot area. Each takes the grid `g` and its first row.
//   pages           week-page (label · habits · Tydzień · Zadania), notes-page (label · Notatki · dots)
// Style: `week-layout` (row and column counts) and `week-theme` (every look choice, by role) are the
// family's shared defaults. A booklet's style.typ takes them and changes only what is its own:
//   #let theme = merge(week-theme, (cover: …))      (merge: lib/style.typ)
// The booklet's format gives the page (work box) the blocks are drawn in.
#import "/lib/lib.typ": *
#import "/lib/components/day-list.typ": in-role, put, date-range, months-nom

// ==== style: the family's shared defaults ====

// Page layout in rows of the grid, top to bottom. The working height sets the total (38 rows on the
// Jottbook formats); Zadania takes whatever is left. Every count is in grid cells.
#let week-layout = (
  step: steps.weeks,
  label-rows: 1,          // week label band
  habit-head-rows: 3,     // habit names are written here
  // habit table: one row a day (7)
  section-rows: 1,        // Tydzień and Zadania heading bands
  day-rows: (2, 2, 2, 2, 2, 4, 4), // Tydzień: Mon–Fri 2 rows (one written line), Sat–Sun 4
  habit-label-cells: 1,   // weekday letter column of the habit table; the rest are habits
  day-label-cells: 2,     // Tydzień: date (left cell, right-aligned) + weekday letter (right cell, centred)
  min-habits: 16,         // the build fails below this
  min-task-rows: 2,       // the build fails if Zadania gets fewer rows
)

// Every look choice of a week page, by role. Text on grid rows has no fixed size: it comes from the
// grid (lib/style.typ → grid-size), times `scale`.
#let week-theme = (
  // heading bands: week label, Tydzień, Zadania, Notatki
  // week label: sized by cap height as a share of the band, centred in it (2026-12-11: bigger, centred;
  // the band has room, so here the grid-row size doesn't apply)
  week: (font: fonts.text, weight: "bold", tracking: 0.3pt, cap: 0.6),  // T48
  dates: (font: fonts.text, cap: 0.45),                                 // 23 – 29 listopada 2026
  // Tydzień, Zadania, Notatki: centred in the band both ways; cap 0.44 keeps the grid-row size
  heading: (font: fonts.text, weight: "bold", tracking: 0.3pt, cap: 0.44),
  band-fill: ink(8%),                                                   // heading rows (screen pick; calibrate W3)
  band-rule: pen("strong"),                                             // 1 pt black above every band
  label-rule: pen("strong"),                                            // 1 pt black under the week label (2026-12-11)
  // day labels
  day-number: (font: fonts.text),
  weekday: (font: fonts.small, scale: 0.85),                            // P W Ś C P S N
  day-off: (weight: "bold"),                                            // added on Saturday and Sunday
  day-off-fill: ink(4%),                                                // weekday column on the weekend (as the calendar)
  number-inset: 0.4mm,                                                  // date: right edge this far inside its cell
  // habit table
  column-fill: ink(4%),                                                 // every other habit column
  rules: (
    frame: rule("strong"),     // habit table outline, under its header
    label: rule("regular"),    // right of the weekday letters
    column: rule("quiet"),     // between habit columns
    day: rule("quiet"),        // habit table: between days; Tydzień: right of the date column
    weekend: rule("regular"),  // habit table: before Saturday
    under-band: rule("strong"), // under the Tydzień, Zadania and Notatki bands (2026-12-11: more visible, was regular)
    // Tydzień, one step stronger than the habit table (2026-12-11: day separators must be stronger)
    days: rule("regular"),     // between days
    days-weekend: rule("strong"), // before Saturday, after Sunday
    month: (paint: black, thickness: rule-weights.strong), // above the 1st of a month: black, to stand out from the weekend lines
    tasks: rule("quiet"),      // between the two Zadania columns
    blank: rule("quiet"),      // write-in lines on undated pages
  ),
  grid-dot: (size: dot-sizes.s, paint: black),                          // 0.3 mm, black (specimen B2/B18)
)

// ==== dates ====

#let week-letters = ("P", "W", "Ś", "C", "P", "S", "N") // Monday first

// Mondays of the weeks that belong to a month: those whose Thursday is in it (as ISO week numbers),
// so every week is in exactly one month.
#let month-weeks(year, month) = {
  let first = datetime(year: year, month: month, day: 1)
  let monday = first - duration(days: first.weekday() - 1)
  range(6).map(k => monday + duration(days: 7 * k)).filter(m => {
    let thu = m + duration(days: 3)
    thu.month() == month and thu.year() == year
  })
}

// Monday of ISO week `week` of `year` (week 1 holds 4 January). Fails if the year has no such week.
#let iso-week-monday(year, week) = {
  let jan4 = datetime(year: year, month: 1, day: 4)
  let monday = jan4 - duration(days: jan4.weekday() - 1) + duration(days: 7 * (week - 1))
  let thu = monday + duration(days: 3)
  assert(week >= 1 and thu.year() == year, message: str(year) + " has no ISO week " + str(week))
  monday
}

// "T51" for a week's Monday.
#let week-name(monday) = "T" + monday.display("[week_number repr:iso padding:none]")

// ==== the grid: helpers every block draws with ====

// The page's grid, from the format's work box and the layout; call inside `context`.
// Columns and rows are whole grid cells, anchored at the spine: right pages count from the left
// edge, left pages from the right.
#let week-grid(layout, theme) = {
  let s = layout.step
  let wb = current-work-box()
  let right-page = is-right()
  let n = calc.floor(wb.width / s + 1e-6)
  let rows = calc.floor(wb.height / s + 1e-6)
  let x(i) = if right-page { i * s } else { wb.width - (n - i) * s }
  let y(r) = r * s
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
  // text in a band of `rows` grid rows, sized by its cap height (role.cap × band height), caps centred
  // in the band; at: left (x = left edge), right (x = right edge) or center (x = centre)
  let in-band(xx, row, role, body, rows: 1, at: left) = {
    let rl = role
    let share = rl.remove("cap")
    let h = rows * s
    let cap = h * share
    let t = in-role(rl, body, size: cap / font-metrics.at(rl.font).cap)
    let by = y(row) + (h + cap) / 2
    if at == center {
      place(top + left, dx: xx - wb.width / 2, dy: by, box(width: wb.width, align(center, t)))
    } else { put(xx, by, t, width: wb.width, right: at == right) }
  }
  (layout: layout, theme: theme, n: n, rows: rows, x: x, y: y, hl: hl, vl: vl, area: area, dot: dot,
   at-left: at-left, at-right: at-right, at-centre: at-centre, in-band: in-band)
}

#let _off(g, i) = if i >= 5 { g.theme.day-off } else { (:) }

// ==== blocks ====

// Heading band: a tinted row under a 1 pt black rule, with an optional name centred in it.
#let heading-band(g, row, name: none) = {
  let (x, y, n) = (g.x, g.y, g.n)
  (g.area)(x(0), y(row), x(n), y(row + 1), g.theme.band-fill)
  (g.hl)(x(0), x(n), y(row), g.theme.band-rule)
  if name != none { (g.in-band)((x(0) + x(n)) / 2, row, g.theme.heading, name, at: center) }
}

// Week label: a band with the week number left and the date range right; write-in lines when
// undated (monday: none). Rows: layout.label-rows. The rule under it: label-rule, drawn last.
#let week-label(g, row, monday) = {
  let (x, y, n, th) = (g.x, g.y, g.n, g.theme)
  heading-band(g, row)
  if monday != none {
    let k = g.layout.label-rows
    (g.in-band)(x(0) + 0.6mm, row, th.week, week-name(monday), rows: k)
    (g.in-band)(x(n) - 0.6mm, row, th.dates, date-range(monday, monday + duration(days: 6)), rows: k, at: right)
  } else {
    (g.in-band)(x(0) + 0.6mm, row, th.week, "T", rows: g.layout.label-rows)
    (g.hl)(x(1), x(3), y(row + 1) - 0.5mm, th.rules.blank)
    (g.hl)(x(n - 10), x(n), y(row + 1) - 0.5mm, th.rules.blank)
  }
}

// The 1 pt rule under the week label. Drawn last on a page, so the block below (a table frame)
// doesn't cover it.
#let label-rule(g, row) = (g.hl)((g.x)(0), (g.x)(g.n), (g.y)(row + g.layout.label-rows), g.theme.label-rule)

// Habit table: header rows for the names (layout.habit-head-rows), then one row a day with the
// weekday letter; every other habit column faded. Rows: habit-head-rows + 7.
#let habit-table(g, row) = {
  let (x, y, n, th, lay) = (g.x, g.y, g.n, g.theme, g.layout)
  let c0 = lay.habit-label-cells
  assert(n - c0 >= lay.min-habits, message: "only " + str(n - c0) + " habit columns; needs " + str(lay.min-habits))
  let (t, h) = (row, row + lay.habit-head-rows)
  let e = h + 7
  for c in range(c0, n) {
    if calc.odd(c - c0) { (g.area)(x(c), y(t), x(c + 1), y(e), th.column-fill) }
  }
  (g.area)(x(0), y(h + 5), x(c0), y(e), th.day-off-fill)
  for c in range(c0 + 1, n) { (g.vl)(x(c), y(t), y(e), th.rules.column) }
  for r in range(h + 1, e) { (g.hl)(x(0), x(n), y(r), if r == h + 5 { th.rules.weekend } else { th.rules.day }) }
  (g.vl)(x(c0), y(t), y(e), th.rules.label)
  (g.hl)(x(0), x(n), y(h), th.rules.frame)
  // frame stroke inside the table's edges, so it lines up with the bands above and below
  let fw = th.rules.frame.thickness
  place(top + left, dx: x(0) + fw / 2, dy: y(t) + fw / 2,
    rect(width: x(n) - x(0) - fw, height: y(e) - y(t) - fw, stroke: th.rules.frame))
  for i in range(7) { (g.at-centre)((x(0) + x(c0)) / 2, h + i, th.weekday, week-letters.at(i), .._off(g, i)) }
}

// Tydzień: the days of the week, date right-aligned in the left label cell, letter centred in the
// right one, dots to write on (layout.day-rows each). `days`: 7 datetimes, or none (undated).
// The block's top line sits on `row` (under the heading band); returns nothing, ends at row + Σ day-rows.
#let week-days(g, row, days) = {
  let (x, y, n, th, lay) = (g.x, g.y, g.n, g.theme, g.layout)
  let c-label = lay.day-label-cells
  let starts = ()
  let r = row
  for h in lay.day-rows { starts.push(r); r += h }
  let end = r
  (g.area)(x(0), y(starts.at(5)), x(c-label), y(end), th.day-off-fill)
  for c in range(c-label + 1, n + 1) { // none on the label column's line
    for rr in range(row + 1, end) { if rr not in starts { (g.dot)(x(c), y(rr)) } }
  }
  for (i, rr) in starts.enumerate() {
    let st = if i == 0 { th.rules.under-band } else if i == 5 { th.rules.days-weekend } else { th.rules.days }
    if days != none and i > 0 and days.at(i).day() == 1 { st = th.rules.month }
    (g.hl)(x(0), x(n), y(rr), st)
    if days != none {
      (g.at-right)(x(c-label - 1) - th.number-inset, rr, th.day-number, str(days.at(i).day()), .._off(g, i))
    }
    (g.at-centre)((x(c-label - 1) + x(c-label)) / 2, rr, th.weekday, week-letters.at(i), .._off(g, i))
  }
  (g.hl)(x(0), x(n), y(end), th.rules.days-weekend)
  (g.vl)(x(c-label), y(row), y(end), th.rules.day)
}

// Zadania: two columns of dots from `row` to the page's last row.
#let week-tasks(g, row) = {
  let (x, y, n, th) = (g.x, g.y, g.n, g.theme)
  (g.hl)(x(0), x(n), y(row), th.rules.under-band)
  let mid = calc.floor(n / 2)
  for c in range(0, n + 1) {
    if c != mid { for r in range(row + 1, g.rows + 1) { (g.dot)(x(c), y(r)) } }
  }
  (g.vl)(x(mid), y(row), y(g.rows), th.rules.tasks)
}

// Dots on every grid point from `row` (its top line excluded) to the page's last row.
#let dot-area(g, row) = {
  let (x, y, n) = (g.x, g.y, g.n)
  for c in range(0, n + 1) { for r in range(row + 1, g.rows + 1) { (g.dot)(x(c), y(r)) } }
}

// ==== pages ====

// One week: label · habit table · Tydzień · Zadania. monday: the week's Monday, or none (undated).
#let week-page(monday, layout: week-layout, theme: week-theme) = context {
  let g = week-grid(layout, theme)
  let days = if monday != none { range(7).map(i => monday + duration(days: i)) }
  let r-habits = layout.label-rows
  let r-week-band = r-habits + layout.habit-head-rows + 7
  let r-week = r-week-band + layout.section-rows
  let r-task-band = r-week + layout.day-rows.sum()
  let r-tasks = r-task-band + layout.section-rows
  assert(g.rows - r-tasks >= layout.min-task-rows, message: "no room left for Zadania: " + str(g.rows - r-tasks) + " rows")
  block(width: 100%, height: 100%, {
    week-label(g, 0, monday)
    habit-table(g, r-habits)
    heading-band(g, r-week-band, name: "Tydzień")
    week-days(g, r-week, days)
    heading-band(g, r-task-band, name: "Zadania")
    week-tasks(g, r-tasks)
    label-rule(g, 0)
  })
}

// Notes for a week: label · a named heading band · dots to the bottom.
#let notes-page(monday, name: "Notatki", layout: week-layout, theme: week-theme) = context {
  let g = week-grid(layout, theme)
  let r-band = layout.label-rows
  block(width: 100%, height: 100%, {
    week-label(g, 0, monday)
    heading-band(g, r-band, name: name)
    let r-notes = r-band + layout.section-rows
    (g.hl)((g.x)(0), (g.x)(g.n), (g.y)(r-notes), theme.rules.under-band)
    dot-area(g, r-notes)
    label-rule(g, 0)
  })
}
