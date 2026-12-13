// Recurring booklets (Alastair method): one row per chore, a name field, then one mark position per
// week or month. Shared by the recurring booklets: recurring-weekly-a6-jott-insert (a quarter per page),
// recurring-monthly-a6-jott-insert (the year per page) and recurring-weekly-monthly-a6-jott-insert (half a year per spread).
//
//   dates     week and month columns (mondays, quarter-mondays, week-cols, month-cols); no drawing
//   drawing   helpers in working-area coordinates: h-line, v-line, mark-dot, grid-label (text on a grid row), name-field
//   page      recurring-page: names on the left, the time columns after them, one page on its own
//   cover     recurring-cover
// Style: `recurring-layout` (grid and rows) and `recurring-theme` (every look choice, by role) are the family's
// shared defaults, the modern style chosen on paper. A booklet's style.typ takes them and changes only its own:
//   #let theme = merge(recurring-theme, (cover: …))      (merge: lib/style.typ)
#import "/lib/lib.typ": *
#import "/lib/components/day-list.typ": in-role, months-nom

// ==== style: the family's shared defaults ====

// Geometry of a recurring page:
//   step:           library grid the page sits on (anchored at the spine)
//   rows-per-chore: grid rows per chore (one handwritten line)
//   header-rows:    grid rows above the chores: month (or quarter) labels, then dates
//   interval-steps: width of the interval field ("2w"), in grid steps
//   min-name:       the name field (name + interval) must be at least this wide; the build fails otherwise
// The number of chores per page comes from the format's working height.
#let recurring-layout = (
  step: steps.fine,
  rows-per-chore: 2,
  header-rows: 2,
  interval-steps: 2,
  min-name: 30mm,
)

// Modern: no table. A grey field per chore flowing into the chore's axis, a dot per column on it.
// Values chosen on paper (recurring-weekly-monthly-a6-jott-insert calibration, 2026-11): the faintest look that prints well.
#let recurring-theme = (
  label: (font: fonts.small),                                          // printed labels: months, dates, heads
  name-field: (paint: ink(4%), radius: 1.2mm, gap: 1mm, taper: 4mm),   // rounded field, tapers to a point; no contour
  chore-axis: (paint: ink(20%), thickness: 0.2pt),                     // from the field's tip to the last column
  week-dot: (size: 0.24mm, paint: black),                              // on the axis, one per column
  month-line: (paint: ink(20%), thickness: 0.2pt),                     // month (quarter) boundaries
  cover: (
    label: (font: fonts.small, size: sizes.tiny, weight: "bold", tracking: 2.5pt),
    title: (font: fonts.text, size: 40pt, weight: "light"),
    span: (font: fonts.small, size: sizes.small, style: "italic"),
    rule: pen("strong"),
  ),
)

// ==== dates ====

// Mondays of a year (each starts a week column). A week belongs to the year (and month) of its Monday.
#let mondays(year) = {
  let d = datetime(year: year, month: 1, day: 1)
  d = d + duration(days: calc.rem(8 - d.weekday(), 7))
  let out = ()
  while d.year() == year {
    out.push(d)
    d = d + duration(days: 7)
  }
  out
}

// Mondays of quarter q (1–4) of a year: 13 or 14.
#let quarter-mondays(year, q) = mondays(year).filter(d => int((d.month() - 1) / 3) + 1 == q)

// Mondays of month m of a year: 4 or 5.
#let month-mondays(year, m) = mondays(year).filter(d => d.month() == m)

// `count` months from month m of a year, across the year's end: ((year, month), …).
#let month-span(year, m, count) = range(count).map(k => {
  let i = (m - 1) + k
  (year + int(i / 12), calc.rem(i, 12) + 1)
})

#let month-short(m) = months-nom.at(m - 1).clusters().slice(0, 3).join() // "sty", "paź"
#let quarter-name(q) = "kw. " + ("I", "II", "III", "IV").at(q - 1) // "kw. I"

// Time columns: top = label above (month or quarter), sub = label on the column, strong = boundary on its left.
#let week-cols(ds) = ds.enumerate().map(((j, d)) => {
  let new-month = j == 0 or ds.at(j - 1).month() != d.month()
  (top: if new-month { month-short(d.month()) } else { none }, sub: str(d.day()), strong: new-month)
})
// sub: "short" (sty, lut: wide columns) | "number" (1–12: 3 mm columns)
#let month-cols(sub: "short") = range(1, 13).map(m => {
  let q = calc.rem(m - 1, 3) == 0
  (top: if q { "Q" + str(int((m - 1) / 3) + 1) } else { none },
   sub: if sub == "number" { str(m) } else { month-short(m) }, strong: q)
})

// Month columns for a month-span, numbered 1–12 (3 mm columns): quarter labels and lines where a quarter
// starts (a year's end is a quarter start too).
#let month-span-cols(span) = span.map(((y, m)) => {
  let q = calc.rem(m - 1, 3) == 0
  (top: if q { "Q" + str(int((m - 1) / 3) + 1) } else { none }, sub: str(m), strong: q)
})

// ==== drawing helpers (coordinates in the working area) ====

#let h-line(x, y, l, s) = place(top + left, dx: x, dy: y, line(length: l, stroke: s))
#let v-line(x, y, l, s) = place(top + left, dx: x, dy: y, line(length: l, angle: 90deg, stroke: s))
#let mark-dot(cx, cy, d) = place(top + left, dx: cx - d.size / 2, dy: cy - d.size / 2,
  circle(radius: d.size / 2, fill: d.paint, stroke: none))

// Label on grid row r (from the top), sized from the grid; anchor: left | center | right of x.
#let grid-label(st, s, r, x, body, anchor: left) = {
  let t = in-role(st.label, body, size: grid-size(s, st.label.font))
  let y = (r + 1) * s - grid-baseline-lift(s, st.label.font)
  if anchor == left { place(top + left, dx: x, dy: y, t) }
  else if anchor == center { place(top + left, dx: x - 10mm, dy: y, box(width: 20mm, align(center, t))) }
  else { place(top + left, dx: x - 30mm, dy: y, box(width: 30mm, align(right, t))) }
}

// Name field: a rounded rectangle whose right end tapers to a point on the chore's axis (x = xe).
#let name-field(x0, xe, cy, hh, nf) = {
  let (r, lt, t) = (nf.radius, nf.taper, 0.05mm)
  let xb = xe - lt
  let (y1, y2) = (cy - hh, cy + hh)
  place(top + left, curve(fill: nf.paint, stroke: nf.at("stroke", default: none),
    curve.move((x0 + r, y1)),
    curve.line((xb, y1)),
    curve.cubic((xb + lt * 0.55, y1), (xe - lt * 0.45, cy - t), (xe, cy - t)),
    curve.line((xe, cy + t)),
    curve.cubic((xe - lt * 0.45, cy + t), (xb + lt * 0.55, y2), (xb, y2)),
    curve.line((x0 + r, y2)),
    curve.quad((x0, y2), (x0, y2 - r)),
    curve.line((x0, y1 + r)),
    curve.quad((x0, y1), (x0 + r, y1)),
    curve.close(),
  ))
}

// ==== page ====

// One recurring page on its own: names from the outer edge (left page) or the spine (right page), the time
// columns after them, ending at the spine (left page) or at the last whole grid column (right page), so the
// columns sit on the grid anchored at the spine. The name field takes what is left.
// cols: week-cols / month-cols; cw: column width; heads: (title, name, interval) labels of the header.
#let recurring-page(cols, cw, layout, theme, heads) = context {
  let (st, s) = (theme, layout.step)
  let b = current-work-box()
  let t1 = if is-right() { calc.floor(b.width / s + 1e-6) * s } else { b.width }
  let t0 = t1 - cols.len() * cw
  assert(t0 >= layout.min-name - 0.001mm,
    message: "name field " + repr(t0) + " is below " + repr(layout.min-name))
  let rows = calc.floor(b.height / s + 1e-6)
  let chores = calc.floor((rows - layout.header-rows) / layout.rows-per-chore)
  let pitch = layout.rows-per-chore * s
  let y0 = layout.header-rows * s
  let y-end = y0 + chores * pitch
  let row-y(r) = y0 + r * pitch + pitch / 2
  let nf = st.name-field
  // header: title on the first row, then the name and interval heads on the row of the dates
  let r-head = layout.header-rows - 1
  grid-label(st, s, 0, 0.8mm, heads.title)
  grid-label(st, s, r-head, 0.8mm, heads.name)
  grid-label(st, s, r-head, t0 - nf.taper - 1.6mm, heads.interval, anchor: center)
  // columns: labels, boundaries between months (quarters)
  for (j, c) in cols.enumerate() {
    let x = t0 + j * cw
    if c.top != none { grid-label(st, s, 0, x + 0.5mm, c.top) }
    grid-label(st, s, r-head, x + cw / 2, c.sub, anchor: center)
    if c.strong and j > 0 { v-line(x, 0mm, y-end, st.month-line) }
  }
  // chores: field, axis, a dot per column
  for r in range(chores) {
    let cy = row-y(r)
    name-field(0mm, t0, cy, pitch / 2 - nf.gap / 2, nf)
    h-line(t0, cy, t1 - t0, st.chore-axis)
    for j in range(cols.len()) { mark-dot(t0 + j * cw + cw / 2, cy, st.week-dot) }
  }
}

// ==== cover ====

// label: small caps line on top; title: the big line; span: what the booklet covers. c: theme.cover.
#let recurring-cover(label, title, span, c) = {
  let t(role, body) = align(center, in-role(role, body, baseline: false))
  place(horizon + center, dy: -10mm, stack(dir: ttb, spacing: 0pt,
    t(c.label, upper(label)), v(4mm),
    t(c.title, title), v(3mm),
    align(center, line(length: 12mm, stroke: c.rule)), v(3.5mm),
    t(c.span, span),
  ))
}
