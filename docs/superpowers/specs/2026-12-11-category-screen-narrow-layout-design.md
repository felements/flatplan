# Category screen on a narrow window — design

## Why

The category screen puts planned payments in a column a third of the screen
wide, next to the actual payments. On a narrow window (below about a 980 px
window) that third is too thin for a planned row's checkbox, two buttons and
description. Stacking the two lists fixes it, but stacked they must never be
confused: it has to be obvious at a glance which list a row belongs to.

## Goals

- Below a breakpoint, planned payments sit above actual payments, in one
  scroll.
- The section you are in is always named on screen.
- The quick-add row (amount, comment, +) stays reachable at the bottom.

## Non-goals

- The wide layout. Above the breakpoint the screen stays exactly as it is
  today: two columns, ⅓ planned and ⅔ actual.
- The header, the rows themselves, the dialogs and the dashboard.

## Approaches

- **A. One scroll, pinned section headers (chosen).** Planned and actual
  are two groups in one scroll; each group's header sticks to the top while
  the group is on screen and is pushed out by the next one. A short planned
  list wastes no room, and it is the layout a phone will need.
- B. Two boxes, each with its own scroll (about 40 / 60 of the height).
  Closer to today's code, but two scroll boxes on a small window are
  cramped, and a short planned list leaves empty space.

## Design

- **Breakpoint:** the screen's own width (the sidebar excluded) below 760 px
  stacks; 760 and up keeps two columns. At 760 side by side the planned
  column is about 250 px, about the narrowest its rows still read at.
  (Builder's call, adjustable.)
- **Stacked body:** a `CustomScrollView` holding two `SliverMainAxisGroup`s —
  planned, then actual — each led by a `PinnedHeaderSliver`. The quick-add
  row sits below the scroll view, outside it, so it never scrolls away.
- **Section headers, stacked only:** a full-width band on a tinted surface
  with a 4 px accent bar on its left edge: gold (`primary`) for planned,
  teal (`secondary`) for actual, the colours their icons already use. Same
  icon and title as today ("Planned Expenses" / "Planned Incomes",
  "Actual Spending" / "Actual Income"); the planned band keeps its + button.
- **Rows, empty states, auto-scroll and focus** are today's: the planned and
  actual row widgets are shared by both layouts, the empty-list texts show
  inside their section, adding a payment scrolls to the newest one, and the
  amount field takes focus on load.

## Left to the builder

- Exact tint and padding of the bands, within `doc/08_design_guidelines.md`.
- How the shared row and input widgets are factored out of the view.

## Done when

- At 700 px the planned header is above the actual header, and scrolling
  down to the payments leaves "Actual Spending" pinned at the top with
  "Planned Expenses" gone.
- The narrow-screen test holds the category with a planned payment at 520
  and 400 px too, which today it cannot.
- At 1400 px the screen is unchanged: the existing tests pass untouched.
