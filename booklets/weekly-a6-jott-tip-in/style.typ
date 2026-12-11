// Booklet styles for weekly-a6-jott-tip-in: the shared week styles (/lib/components/week.typ).
// Change a shared look there (it changes weekly-a6-jott-insert too); put a look that is only this
// booklet's here, with merge (this booklet's values win, key by key):
//   #let theme = merge(week-theme, (band-fill: ink(6%)))
#import "/lib/lib.typ": *
#import "/lib/components/week.typ": week-layout, week-theme

// ---- page layout: the shared one. On the 88 mm leaf: 22 columns, so 21 habits ----
#let layout = week-layout

// ---- theme: the shared week theme ----
#let theme = week-theme
