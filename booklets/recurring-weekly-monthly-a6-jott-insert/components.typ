// Recurring chores (Alastair method): one row per chore, a name field, then one mark position per
// week or month. A spread is a name field on the left page, the time columns after it; when they don't fit
// on the right page, the first months move to the left page beside the names, so the fold falls on a
// month (quarter) boundary.
//
// Two styles share this geometry and differ only in roles (style.typ): classic (a table) and modern
// (a grey field per chore flowing into the chore's axis).
#import "/lib/lib.typ": *
#import "/lib/components/day-list.typ": in-role
// Dates and drawing helpers are shared with the other recurring booklets (/lib/components/recurring.typ).
#import "/lib/components/recurring.typ": (mondays, month-short, week-cols, month-cols, recurring-cover,
  h-line as _h, v-line as _v, mark-dot as _dot, grid-label as _label, name-field as _field)

// ==== geometry ====

// g: the shared geometry of one spread.
#let _geometry(preset, cols, cw, box) = {
  let s = preset.step
  let n-cols = calc.floor(box.width / s + 1e-6)
  let rows = calc.floor(box.height / s + 1e-6)
  let chores = calc.floor((rows - preset.header-rows) / preset.rows-per-chore)
  // fewest columns moved to the left page, cut at a strong boundary
  let cuts = cols.enumerate().filter(((j, c)) => c.strong).map(((j, c)) => j)
  let a = cuts.find(a => (cols.len() - a) * cw <= n-cols * s + 0.001mm)
  assert(a != none, message: "time columns don't fit on the right page")
  let field = box.width - a * cw
  assert(field >= preset.min-name, message: "name field " + repr(field) + " is below " + repr(preset.min-name))
  let pitch = preset.rows-per-chore * s
  (s: s, w: box.width, a: a, field: field, chores: chores, pitch: pitch,
   y0: preset.header-rows * s, y-end: preset.header-rows * s + chores * pitch)
}
#let _row-y(g, r) = g.y0 + r * g.pitch + g.pitch / 2

// ==== parts ====

// Name field on the left page, from the outer edge to x = g.field. heads: (name, interval, sub).
#let _names(g, preset, st, heads) = {
  let s = g.s
  let int-w = preset.interval-steps * s
  let r-head = preset.header-rows - 1
  if st.kind == "classic" {
    let name-w = g.field - int-w
    for k in range(g.chores + 1) {
      _h(0mm, g.y0 + k * g.pitch, g.field, if k == 0 { st.header-rule } else { st.row-rule })
    }
    _v(name-w, g.y0, g.chores * g.pitch, st.interval-rule)
    _label(st, s, r-head, 0mm, heads.name)
    if heads.sub != none { _label(st, s, r-head, name-w - 1mm, heads.sub, anchor: right) }
    _label(st, s, r-head, name-w + int-w / 2, heads.interval, anchor: center)
  } else {
    let nf = st.name-field
    let xb = g.field - nf.taper
    for r in range(g.chores) { _field(0mm, g.field, _row-y(g, r), g.pitch / 2 - nf.gap / 2, nf) }
    _label(st, s, r-head, 0.8mm, heads.name)
    if heads.sub != none { _label(st, s, r-head, xb - 4.4mm, heads.sub, anchor: right) }
    _label(st, s, r-head, xb - 1.6mm, heads.interval, anchor: center)
  }
}

// Time columns from x0. right: on the right page (modern centres them and runs the axes edge to edge).
#let _area(g, st, x0, cols, cw, right) = {
  let s = g.s
  let w = cols.len() * cw
  if st.center-right and right { x0 += (g.w - w) / 2 }
  for (j, c) in cols.enumerate() {
    let x = x0 + j * cw
    if c.top != none { _label(st, s, 0, x + 0.5mm, c.top) }
    _label(st, s, 1, x + cw / 2, c.sub, anchor: center)
    if c.strong { _v(x, 0mm, g.y-end, st.month-line) }
  }
  _v(x0 + w, 0mm, g.y-end, st.month-line)
  if st.kind == "classic" {
    for k in range(g.chores + 1) { _h(x0, g.y0 + k * g.pitch, w, if k == 0 { st.header-rule } else { st.row-rule }) }
    if st.weeks == "lines" {
      for (j, c) in cols.enumerate() { if not c.strong { _v(x0 + j * cw, s, g.y-end - s, st.week-line) } }
      return
    }
  } else {
    // axes run on to the spine edge of the page (through the inside margin), so a row reads across the fold;
    // on the right page they also run to the outer edge of the working area when the columns are centred
    let a0 = if right { -g.spine } else { x0 }
    let a1 = if right { if st.center-right { g.w } else { x0 + w } } else { x0 + w + g.spine }
    for r in range(g.chores) { _h(a0, _row-y(g, r), a1 - a0, st.chore-axis) }
  }
  for r in range(g.chores) {
    for j in range(cols.len()) { _dot(x0 + j * cw + cw / 2, _row-y(g, r), st.week-dot) }
  }
}

// ==== a spread ====

// One spread: left page (names + the first columns), pagebreak, right page (the rest).
// Must start on a left page. cw: column width (grid steps); heads: name-field labels.
#let recurring-spread(cols, cw, preset, st, heads) = {
  // spine: the inside margin, which the axes cross to reach the fold
  let geo() = _geometry(preset, cols, cw, current-work-box()) + (spine: booklet-format().physical.inside)
  context {
    let g = geo()
    _names(g, preset, st, heads)
    if g.a > 0 { _area(g, st, g.w - g.a * cw, cols.slice(0, g.a), cw, false) }
    else if st.kind == "modern" { // names reach the spine side: their axes still run on to the spine edge
      for r in range(g.chores) { _h(g.w, _row-y(g, r), g.spine, st.chore-axis) }
    }
  }
  pagebreak()
  context {
    let g = geo()
    _area(g, st, 0mm, cols.slice(g.a), cw, true)
  }
}

// ==== cover ====

#let cover-page(year, c) = recurring-cover("zadania cykliczne", str(year), "tygodnie · miesiące",
  c + (title: c.year))
