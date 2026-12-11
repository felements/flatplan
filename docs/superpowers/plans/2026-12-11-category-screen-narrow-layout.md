# Category Screen Narrow Layout Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Below 760 px of screen width the category screen stacks planned payments above actual ones in one scroll with pinned, colour-coded section headers; at 760 and up it stays exactly as today.

**Architecture:** `CategoryDetailView` wraps its body in a `LayoutBuilder`. Wide keeps today's `Row` of two panels. Narrow builds a `CustomScrollView` of two `SliverMainAxisGroup`s, each led by a `PinnedHeaderSliver` band, with the quick-add row below the scroll view. Both layouts share the row builders.

**Tech Stack:** Flutter 3.50 (`package:material_ui`), hooks_riverpod, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-11-category-screen-narrow-layout-design.md`

## Global Constraints

- Breakpoint: the screen's own width `< 760` stacks; `>= 760` keeps the two columns unchanged.
- Bands (stacked only): full width, tinted surface, 4 px accent bar on the left edge — `colorScheme.primary` for planned, `colorScheme.secondary` for actual.
- Titles unchanged: "Planned Expenses" / "Planned Incomes", "Actual Spending" / "Actual Income". Planned band keeps its + button (tooltip-less `InkWell` as today).
- Styling within `doc/08_design_guidelines.md` (12 px radius on inputs/buttons, Outfit, palette).
- Every user-visible change adds a `CHANGELOG.md` line under `## [Unreleased]`.

## Review Focus

- Empty planned list while stacked: "No planned expenses." shows inside the planned section, and the actual band follows it.
- Adding a payment while stacked scrolls to the newest payment (the scroll controller must be on the `CustomScrollView`).
- Resizing the window across 760 while typing keeps the text already in the amount field.
- An income category's bands read "Planned Incomes" / "Actual Income".
- A long planned list: its band stays pinned while scrolling through it, and the quick-add row stays on screen.

---

### Task 1: Factor the fact row and the quick-add row out of the fact panel

**Files:**
- Modify: `lib/src/views/category_detail_view.dart` (`_buildFactExpensesPanel`, ~755–912)

**Interfaces:**
- Produces, as methods of `CategoryDetailView`:
  - `Widget _buildFactRow(WidgetRef ref, ThemeData theme, ColorScheme colorScheme, Category category, FactExpense fact, NumberFormat format)` — today's `ListTile`.
  - `Widget _buildQuickAddRow(WidgetRef ref, ColorScheme colorScheme, TextEditingController amountController, TextEditingController commentController, FocusNode amountFocusNode, ScrollController factScrollController)` — today's bordered input `Container`.
  - `String _plannedTitle(Category c)`, `String _actualTitle(Category c)`, `String _noPlannedText(Category c)`, `String _noActualText(Category c)` — the income/expense wording now inlined in both panels.

- [ ] **Step 1:** Move the code into those methods; `_buildFactExpensesPanel` and `_buildPlannedExpensesPanel` call them. No behaviour change.
- [ ] **Step 2:** Run `flutter analyze` (expect: No issues found) and `flutter test` (expect: All tests passed).
- [ ] **Step 3:** Commit `refactor: share the category screen's fact row and quick-add row`.

### Task 2: Stack the lists below 760 px

**Files:**
- Modify: `lib/src/views/category_detail_view.dart`
- Create: `test/category_detail_stacked_test.dart`
- Modify: `test/category_detail_narrow_test.dart` (housing at all four widths)
- Modify: `doc/03_ui_pages_components.md` (category screen section), `CHANGELOG.md` (Changed)

**Interfaces:**
- Consumes: Task 1's methods.
- Produces: `const double categoryStackBreakpoint = 760;` (top level, public so tests use it); `Widget _buildStackedBody(...)`; `Widget _buildSectionBand({required ColorScheme colorScheme, required ThemeData theme, required IconData icon, required Color accent, required String title, Widget? trailing})`.

- [ ] **Step 1: Write the failing tests** in `test/category_detail_stacked_test.dart` (Outfit loaded as in `category_detail_narrow_test.dart`; pump the view inside `runAsync` as the other detail tests do; the fixture has one expense category with 2 planned payments and 30 fact payments, and one income category with none of either):
  - `stacks planned above actual below the breakpoint` — at 700×900: `tester.getTopLeft(find.text('Planned Expenses')).dy < tester.getTopLeft(find.text('Actual Spending')).dy`, and both have the same `dx`.
  - `keeps two columns at the breakpoint` — at 760×900 (and 1400×900): same `dy`, `Actual Spending` has the larger `dx`.
  - `pins the actual band once scrolled to the payments` — at 700×900, `tester.drag(find.byType(CustomScrollView), const Offset(0, -2000))`, settle: `find.text('Actual Spending')` hit-testable at the top of the scroll view (`dy` within 4 px of the scroll view's top), `find.text('Planned Expenses')` not hit-testable.
  - `pins the planned band while scrolling planned payments` — at 700×500 with 12 planned payments: drag up 300 px; `Planned Expenses` still at the scroll view's top.
  - `keeps the quick-add row on screen while scrolling` — after the 2000 px drag, the `Amount` `TextField` is hit-testable.
  - `scrolls to a new payment when stacked` — at 700×900, enter `7.77` in Amount, submit; after settle, `find.text('€7.77')` hit-testable. Flush the 500 ms save (`tester.pump(const Duration(milliseconds: 600))`).
  - `shows the empty texts inside their sections` — income category at 700×900: `No planned incomes.` lies between the `Planned Incomes` and `Actual Income` bands by `dy`; `No actual income yet.` lies below `Actual Income`.
  - `keeps typed text across the breakpoint` — at 1000×900 enter `12` in Amount, resize to 700×900, pump: the Amount field's controller text is `12`.
- [ ] **Step 2:** In `test/category_detail_narrow_test.dart`, give housing all four widths and drop the comment about the planned list being too narrow. Run both test files; expect the stacked tests and housing 520/400 to FAIL.
- [ ] **Step 3: Implement.** `LayoutBuilder` around the body's content; `constraints.maxWidth < categoryStackBreakpoint` → `_buildStackedBody`, else today's `Row`. Stacked body: `Column([Expanded(CustomScrollView(controller: factScrollController, slivers: [planned group, actual group])), _buildQuickAddRow(...)])`. Each group: `SliverMainAxisGroup(slivers: [PinnedHeaderSliver(child: band), SliverPadding(horizontal 8) + SliverList.builder of rows | SliverToBoxAdapter(empty text, padded 20)])`. Band: `Container` on `surfaceContainerHigh`, left `BorderSide(color: accent, width: 4)`, padding `fromLTRB(16, 14, 12, 14)`, icon 18 px in `accent`, title `titleMedium` w600 (as the panels), `trailing` the + button for planned. Keep the amount field's `TextField` keyed (`ValueKey('quick-add-amount')`) so a layout switch keeps its state; controllers already live in hooks.
- [ ] **Step 4:** Run `flutter test test/category_detail_stacked_test.dart test/category_detail_narrow_test.dart` (expect: All tests passed), then `flutter analyze` and the full `flutter test`.
- [ ] **Step 5:** Docs: in `doc/03_ui_pages_components.md` under the category screen, one bullet describing the stacked layout below 760 px. `CHANGELOG.md` → Unreleased → Changed: one entry for the narrow layout.
- [ ] **Step 6:** Commit `feat: stack planned and actual payments on a narrow category screen`.
