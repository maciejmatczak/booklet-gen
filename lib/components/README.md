# Shared components

A component lives in its booklet (`booklets/<name>/components.typ`) and moves here only when a
second booklet needs it ("promote on second use"). See the README → Conventions → Components.

| Component      | What                                                                 | Used by                                         |
|----------------|----------------------------------------------------------------------|-------------------------------------------------|
| `day-list.typ` | Day list on the library grid: pagination, day row, page, title page   | `calendar-a6-home`, `calendar-a6-jott-insert`   |
| `week.typ`     | Week pages: blocks (week label, heading band, habit table, Tydzień, Zadania, dots), `week-page`, `notes-page`, week dates; the family's shared `week-layout` + `week-theme` | `weekly-a6-jott-insert`, `weekly-a6-jott-tip-in` |
| `recurring.typ`  | Recurring booklets: week and month columns, name field flowing into the chore's axis, `recurring-page` (one page on its own), `recurring-cover`; the family's shared `recurring-layout` + `recurring-theme` (modern, chosen on paper) | `recurring-weekly-a6-jott-insert`, `recurring-monthly-a6-jott-insert`; `recurring-weekly-monthly-a6-jott-insert` (dates, drawing helpers, cover) |

Numbers that differ per grid or format live in presets in each booklet's `style.typ`.

**Shared style of a family.** A component used by several booklets of one kind (the weeklies, the recurring booklets) carries the
family's defaults (`week-layout`, `week-theme`). Each booklet's `style.typ` takes them and changes only its own
looks with `merge` (lib/style.typ: the booklet's values win, key by key). A look for the whole family is
changed in the component; a look for one booklet in its `style.typ`.
