// Booklet template: turns a physical format into Typst page setup.
//
// Usage (top of a booklet):
//   #import "/lib/template.typ": booklet
//   #show: booklet.with(format: a6-home)   (format is required)
#import "formats.typ": work-box
#import "style.typ": fonts, sizes

// Format of the current booklet, readable by components.
// No default: outside a booklet (or before its format is known) it's none, and asking for it fails.
#let current-format = state("booklet-format", none)

// The booklet's format; use inside `context`. One format per booklet, so the final value is the
// format on every page, page 1 included (its background is laid out before the update takes effect).
#let booklet-format() = {
  let f = current-format.final()
  assert(f != none, message: "no booklet format: use `#show: booklet.with(format: …)`")
  f
}

// Is the current page a right-hand page? (Page 1 is the cover: right.)
// Must be called inside `context`.
#let is-right() = calc.odd(here().page())

// Working area of the current page, in page coordinates; use inside `context`.
// Handy for page backgrounds that anchor to the spine (e.g. grids).
#let current-work-box() = work-box(booklet-format(), is-right())

#let booklet(format: none, background: none, body) = {
  assert(format != none, message: "booklet: pass the format, e.g. `#show: booklet.with(format: a6-jott-insert)`")
  // `set page` must come before any content, or Typst starts an extra page.
  set page(
    width: format.page.width,
    height: format.page.height,
    margin: format.physical, // inside/outside: mirrored on left/right pages
    background: background,
  )
  set text(font: fonts.text, size: sizes.body)
  current-format.update(format)
  body
  // Pad with blank pages to a multiple of 4 (each folded sheet = 4 pages).
  // The marker pins "last content page"; asking the padding's own location
  // instead makes the layout oscillate.
  [#metadata(none) <booklet-content-end>]
  context {
    let n = locate(<booklet-content-end>).page()
    let missing = calc.rem(4 - calc.rem(n, 4), 4)
    // Final page count and format, read by imposition (task print).
    [#metadata(n + missing) <booklet-pages>]
    [#metadata(format.name) <booklet-format>]
    for _ in range(missing) { pagebreak() }
  }
}
