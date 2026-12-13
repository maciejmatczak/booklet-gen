// Shared style: a library of named options. Booklets pick and apply them.
// Black toner only (laser printer): lightness comes from thinner lines, smaller dots and dashes,
// Grey (`greys`) looked checkered at every level on the first specimen print (2026-11-21), but that was
// printed from a browser (low-resolution raster); retest from SumatraPDF before ruling grey out.
// Choices are made on paper with booklets/style-specimen-a4.
// Booklet-specific styles go in booklets/<name>/style.typ (a calendar keeps them in one `theme`).

// ---- fonts, by role ----
#let fonts = (
  text: "Literata",
  small: "Literata", // small text; Literata 7pt (optical size) was tried and read worse on paper
  hand: "Caveat", // handwriting: printed entries that should read as written in
)
// Font proportions per em, measured from the font files: cap height, x-height, descender depth.
#let font-metrics = (
  "Literata": (cap: 0.7, x: 0.507, desc: 0.23),
  "Literata 7pt": (cap: 0.7, x: 0.519, desc: 0.23),
  "Caveat": (cap: 0.61, x: 0.4, desc: 0.245),
)

// Below this size, use fonts.small.
#let small-threshold = 7.5pt

// Text in a given size, with the font for that size picked automatically.
#let txt(size, body) = text(font: if size <= small-threshold { fonts.small } else { fonts.text }, size: size, body)

// ---- named text sizes (clean-design line) ----
#let sizes = (
  tiny: 5.5pt,
  small: 6.5pt,
  body: 8pt,
  large: 10pt,
  title: 14pt,
)

// ---- lines ----
// Lines under ≈ 0.5 pt printed the same from a browser; from SumatraPDF thin weights separate
// (specimen E, 2026-11-21, see docs/printing.md → How to print). Weights are chosen on sheet E.
#let weights = (
  hairline: 0.25pt, // ≈ 2 printer dots at 600 dpi
  thin: 0.4pt,
  regular: 0.6pt,
  strong: 1pt,
  heavy: 1.5pt,
)
#let dashes = (
  solid: none,
  dotted: "dotted",
  dashed: "dashed",
  loose-dotted: "loosely-dotted",
)
// ---- grey ----
// Ink share: 100 % is solid black, less is a laser halftone (lighter, finer; check on paper).
#let greys = (
  black: 100%,
  dark: 70%,
  mid: 50%,
  light: 35%,
)
// Paint for an ink share: ink(50%) or ink(greys.mid).
#let ink(share) = luma(100% - share)

// A stroke from named options: pen("hairline"), pen("thin", dash: "dotted"), pen("thin", grey: "mid").
#let pen(weight, dash: "solid", grey: "black") = (paint: ink(greys.at(grey)), thickness: weights.at(weight), dash: dashes.at(dash))

// Rule levels for page structure, black, in printer dots (600 dpi, 1 dot = 0.12 pt).
// Chosen on paper from SumatraPDF (specimen E1 · E2 · E4, 2026-11-29). One level per role:
//   quiet:   between days, date box; table rows and columns
//   regular: after a week, under a page title; table section (before the weekend)
//   strong:  above a new month; table frame and header
#let rule-weights = (
  quiet: 0.12pt,   // 1 dot
  regular: 0.24pt, // 2 dots
  strong: 0.48pt,  // 4 dots
)
// All rules print at 50 % grey, like the grid lines (specimen F6, 2026-11-29): three levels by weight, one grey.
#let rule-grey = greys.mid
#let rule(level) = (paint: ink(rule-grey), thickness: rule-weights.at(level))

// Grid lines (lined and squared paper), both steps: hairline at 50 % grey (specimen C3/C15, D3/D15,
// 2026-11-29). The grey shows a printer pattern, but solid black reads too heavy: the lesser evil.
// 35 % gave lines that print darker at random (D4).
#let grid-line = pen("hairline", grey: "mid")

// ---- grids ----
#let steps = (
  standard: 5mm,
  weeks: 3.55mm, // Hobonichi Weeks
  fine: 3mm,     // recurring booklets: a quarter of weeks next to the names
)
// ---- text on grid rows ----
// Text set on a grid row takes its size from the grid, not from a fixed size:
// its lowercase (x-height) is a share of the grid step, whatever the font,
// so different fonts on one grid look the same size.
// Chosen on paper per step (specimen H1/H4, H9/H12, 2026-11-29); both give an x-height of ≈ 1.15–1.2 mm:
//   5 mm:    0.24 → Literata ≈ 6.7 pt, Caveat ≈ 8.5 pt
//   3.55 mm: 0.32 → Literata ≈ 6.35 pt, Caveat ≈ 8.05 pt
//   3 mm:    0.35 → Literata ≈ 5.9 pt (x-height ≈ 1.05 mm; starting value, not checked on paper)
#let grid-x-shares = (standard: 0.24, weeks: 0.32, fine: 0.35)
#let grid-x-share(step) = {
  let key = steps.keys().find(k => steps.at(k) == step)
  assert(key != none and key in grid-x-shares, message: "no grid-x-share for step " + repr(step))
  grid-x-shares.at(key)
}
#let grid-size(step, font) = step * grid-x-share(step) / font-metrics.at(font).x
// Baseline of grid text, measured up from the row's bottom line: ⅔ of the descender depth, so text
// sits close to the row like writing, tails just touching it (specimen H3/H11, 2026-11-29; the full
// descender + 0.1 mm looked afloat).
#let grid-baseline-share = 2 / 3
#let grid-baseline-lift(step, font) = grid-size(step, font) * font-metrics.at(font).desc * grid-baseline-share

#let dot-sizes = (
  xs: 0.2mm,
  s: 0.3mm, // chosen on paper (specimen B2/B18): 0.3 mm, black, on both steps
  m: 0.4mm,
  l: 0.5mm,
)

// Grid positions along one axis of a given length.
// anchor: where counting starts (left/top, or right/bottom for the far side).
// phase: offset of the first position from the anchor, e.g. to align a grid to the fold.
#let _ticks(length, step, anchor, phase) = {
  let n = int((length - phase) / step)
  range(n + 1).map(i => {
    let d = phase + i * step
    if anchor in (left, top) { d } else { length - d }
  })
}

// Grid utilities: each fills the space it is given (e.g. a block or a placed box).
// anchor-x: left or right. Usually the spine side, so grids line up across a spread.
#let _grid-area(width, height, draw) = box(width: width, height: height, layout(sz => draw(sz.width, sz.height)))

// skip: none, or (i, j) => bool to leave out the dot in column i (counted from anchor-x)
// and row j (from the top), e.g. where a rule or a box edge is drawn over the grid.
#let dots(width: 100%, height: 100%, step: steps.standard, dot: dot-sizes.s, paint: black, anchor-x: left, phase: (0mm, 0mm), skip: none) = {
  _grid-area(width, height, (w, h) => {
    for (i, x) in _ticks(w, step, anchor-x, phase.at(0)).enumerate() {
      for (j, y) in _ticks(h, step, top, phase.at(1)).enumerate() {
        if skip == none or not skip(i, j) {
          place(dx: x - dot / 2, dy: y - dot / 2, circle(radius: dot / 2, fill: paint, stroke: none))
        }
      }
    }
  })
}

#let lines(width: 100%, height: 100%, step: steps.standard, stroke: grid-line, phase: 0mm) = {
  _grid-area(width, height, (w, h) => {
    for y in _ticks(h, step, top, phase) { place(dx: 0mm, dy: y, line(length: w, stroke: stroke)) }
  })
}

#let squares(width: 100%, height: 100%, step: steps.standard, stroke: grid-line, anchor-x: left, phase: (0mm, 0mm)) = {
  _grid-area(width, height, (w, h) => {
    for y in _ticks(h, step, top, phase.at(1)) { place(dx: 0mm, dy: y, line(length: w, stroke: stroke)) }
    for x in _ticks(w, step, anchor-x, phase.at(0)) { place(dx: x, dy: 0mm, line(length: h, angle: 90deg, stroke: stroke)) }
  })
}

// Phase that puts grid points at whole steps from a reference line (e.g. the fold),
// given the distance from that line to the area's edge.
#let phase-from(distance, step) = {
  let r = calc.rem(distance / step, 1)
  if r == 0 { 0mm } else { (1 - r) * step }
}

// ---- themes ----
// A booklet's theme on top of a shared one: `over` wins, nested dictionaries are merged key by key
// (so a booklet changes one rule without restating the others). Keys `over` adds are kept.
#let merge(base, over) = {
  let out = base
  for (k, v) in over {
    out.insert(k, if type(v) == dictionary and type(base.at(k, default: none)) == dictionary { merge(base.at(k), v) } else { v })
  }
  out
}
