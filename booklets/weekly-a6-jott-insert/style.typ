// Booklet styles for weekly-a6-jott-insert: the shared week styles (/lib/components/week.typ) plus
// what only this booklet has, its cover. Change a shared look there; change only this booklet's look here
// (merge: this booklet's values win, key by key).
#import "/lib/lib.typ": *
#import "/lib/components/week.typ": week-layout, week-theme

// ---- page layout: the shared one (rows of the 3.55 mm grid; the build checks that they fit) ----
#let layout = week-layout

// ---- theme: the shared week theme + this booklet's cover ----
#let theme = merge(week-theme, (
  cover: (
    label: (font: fonts.small, size: sizes.tiny, weight: "bold", tracking: 2.5pt), // TYGODNIE
    title: (font: fonts.text, size: 28pt, weight: "light"),                        // grudzień
    year: (font: fonts.small, size: sizes.small, style: "italic"),                 // 2026
    rule: pen("strong"),
  ),
))
