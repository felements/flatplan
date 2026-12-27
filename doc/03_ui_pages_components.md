# Stage 3: UI Pages & Components

## General Guidelines
- **Responsive Layout**: Utilize the space of large desktop panels (e.g., a two-panel / master-detail layout) and adapt gracefully for small laptops by falling back to a classic navigation approach for subscreens.
- **Native Look & Feel**: Utilize standard approaches regarding general components to feel native on Windows, GNOME, and macOS frameworks.

## Overall Desktop Layout
As a desktop application, the app should use a spacious layout (e.g., Navigation Rail on the left or a standard Top App Bar, and a Master-Detail or expansive grid layout for the main content).

## 1. Dashboard Page (Home)
The primary view acting as the control center for the active period.

### Components
- **Header Selection**: 
  - Dropdown or Prev/Next arrows to switch the active period.
  - "Create Next Period" button (visible if the chronological next period doesn't exist).
- **Period Actions Menu** (⋮ beside the period title), for the period being viewed, current or past:
  - **Edit Period**: a dialog to rename the period and move its start date. Days another period already starts on cannot be picked. A date that carries the period past a neighbour shows a warning naming it, since periods run in start-date order and the move changes end dates and which period is current. The end date stays derived, and the YAML file keeps its original name.
  - **Manage Categories**: opens the category editor.
- **Summary CardsRow (Computed Stats)**:
  - *Total Budget (plan)*: planned expenses against planned income.
  - *Total Spent (fact)*: actual spending against actual income received (pacing).
  - *Over Budget*: the sum, per expense category, of what was spent beyond its limit. Only overshoots count; a category under its limit contributes nothing, so this is how far the period as a whole has left the plan. The subtitle counts the categories over limit. Green at zero, gold up to a tenth of the total budget, coral beyond.
  - *Free Money*: actual income minus planned expenses (with every overshoot taken at its actual spend).
  - *Top tags*: shown only when a payment this period carries a `#tag`. The three tags with the most spending this period, each with its sum in this period and across every period (columns "period" and "total"). A payment with several tags counts in full under each one; income is ignored. Same 260 px width and height as the other cards — three rows is what fits at that height.
- **Category Lists (Mandatory & Optional scopes)**:
  - Two distinct sections or columns separating `isMandatory=true` and `isMandatory=false`.
  - **Category ListTile**:
    - Displays: Category Name, Spent vs Limit, and Daily Allowance Remaining (if `isDailyAllowance` is true; never for an income).
    - **Heat Indicator**: A linear progress bar that turns Red if `Spent > Limit`.
    - Tapping opens the **Category Detail Page**.

## 2. Category Detail Page
A focused view for managing a specific category's expenses in the current period.

### Components
- **Top Bar**: Category Name, Total Limit, Total Spent, Remaining. Back button to Dashboard.
- **Budget scale** (daily-allowance categories, under the top bar, full width; `CategoryBudgetScale`): headline figures on the left — safe per shop and per day left with basket advice; per day left and the typical purchase without it; per day left alone otherwise; in coral with how far over once the limit is exceeded; averaged per day against planned for a finished period. Beside them a card with two bars on one axis, from zero to the largest of the limit, what is spent and the projection, each crossed by a mark at the limit (`Limit {amount}` above the first):
  - **Budget**: spent (teal), anything beyond the limit (coral), then the small-purchase reserve (muted) and the shops money (gold) cut into the shops still to come; without basket advice, what remains (gold), cut into typical purchases when there is one. A wrapping legend under the bar names each part with its amount, the shop count to one decimal so safe per shop can be checked by hand. "Small purchases reserve used up" replaces the reserve once it is spent.
  - **Forecast**, when last period's pace is known: spent, then further spending at that pace — soft teal up to the limit, hatched coral beyond it — with "At last period's pace, {rate} / day → {total} · {overshoot} over budget" (or "{amount} under the limit").
  - Below 760 px of screen width the figures sit in a row above the card, and the whole scale leaves the fixed header for the top of the stacked scroll, so it scrolls away with the lists and a short window keeps the input row. A limit of zero shows the figures without the card.
- **Planned Expenses Section**:
  - List of `PlannedExpense` items.
  - Displays: Description, Amount, Due Date.
  - Interaction: Checking the box opens a "Mark as paid" dialog ("Mark as received" for an income) holding the planned amount, selected; Enter keeps it, typing replaces it. Confirming sets `isCompleted` and records the entered amount as a `FactExpense` linked to the planned one; Cancel leaves it unchecked. The planned amount is never changed, so the next period still plans the usual figure. Unchecking asks nothing and removes the linked fact.
  - A checked row whose linked fact differs from the plan shows the actual figure after the planned one ("€600.00 paid €615.40").
  - Interaction: Swipe or click to edit/delete.
- **Fact Expenses Section**:
  - List of `FactExpense` items, ordered chronologically.
  - Displays: Amount, Optional Comment/Merchant, Time of entry, "One-Time" badge.
  - `#tags` in the comment are cut out of the text wherever they were typed and drawn as teal chips after it, in the order written. The stored comment keeps the text as typed.
  - Interaction: Tap to edit, swipe/hover to delete.
- **Quick Action FAB (Floating Action Button)** / Input Row:
  - Always-visible row at the bottom to quickly type amount + comment and hit Enter to add a `FactExpense`. The list then scrolls to the new payment.
  - Checkbox toggle for "One-time only (do not copy to next period)".

### Layout
- At 760 px of screen width and up (the sidebar excluded), the planned section is a column a third of the screen wide, beside the fact section.
- Below 760 px the two sections stack in one scroll: planned above, facts below, with the input row fixed under the scroll. Each section opens with a full-width band — its icon and title on a surface tinted with its accent, and a 4 px bar of it on the left edge: gold for planned, teal for facts. A band sticks to the top while its section is on screen and is pushed out by the next one, so the list in view is always named.

## 3. Period Initialization Dialog/Page
Triggered when starting a new period.

### Components
- **Source Selector**: "Based on Template" or "Based on [Previous Month]".
- **Date Configurator**: Select `startDate` (e.g., 7th of the month). The `endDate` is auto-calculated.
- **Base Currency Selector**.
- **Review Step**: Shows the list of categories and planned expenses to be carried over. Allows quick adjustments before generating the YAML file.

## 4. Settings Page
- Vault card: the open vault's name and location, an access-error banner when it cannot be opened, the list of unreadable period files, the list of copies of a period (each with its file name, its date, the file FlatPlan shows instead, and a hint on comparing and deleting it, worded for a local or a remote vault), and a "Manage vaults" button.
- AI stats toggle, active tracking instance (period creation and rollover), and the About section.

## 5. Vault Switcher (sidebar footer)
- Sits above the Settings item: vault name with an up/down chevron; for a remote vault a one-line sync status ("Synced 2 min ago", "3 changes pending", "Offline", "Sync failed"); "Needs attention" when the vault cannot be opened.
- Tapping opens a menu listing every vault (check on the current one), then "Manage vaults…".

## 6. Vault Management (`/settings/vaults`)
- List: one card per vault with name, location line, "Current" and "Needs attention" chips, sync status and "Sync now" for an open remote vault, and an overflow menu with Edit and Remove. Removing asks for confirmation and never deletes user files; the last vault cannot be removed.
- Form (`/settings/vaults/new`, `/settings/vaults/:id/edit`): a kind chooser (only "Local folder" today; each remote provider adds one descriptor and one form), then the kind's form. The local form takes a name and, on desktop, an optional folder; without a folder the vault is stored inside the app, which is the only option on mobile.

## 7. Vault Unavailable View (dashboard)
- Shown instead of the dashboard when the selected vault cannot be opened, or its folder went missing or lost every period file during the session: the reason, "Check again", and "Open vault settings". For a folder emptied of period files it also offers "Use this folder as it is", for a folder emptied on purpose. Other vaults stay reachable from the switcher.

## 7a. Save and copy notices (dashboard and shell)
- **Unsaved edits banner** (error colours, above the cards, also in the unavailable view): one line per period whose changes are not saved yet, with the reason; it goes once they are saved.
- **Copies banner** (tertiary colours): "N copies of period files are in the vault" with "View copies", which opens Settings.
- **SnackBar** at the moment it happens: a save that met another version (which one is in the period file and which side file holds the other), a save that failed, and a vault folder that stops answering.
- **Dialogs** for a category or planned expense removed elsewhere close with a SnackBar saying the change was not applied.

## 8. Stats Page (`/stats`)
- Reached from the sidebar's Stats item, under Today. A graph of recorded (fact) payments, one point per period, to show whether spending is falling or some months always run higher.
- **Subject list** (left card): a search box, then groups Totals (All), Expenses, Income and Tags, each row with a checkbox; a ticked row shows its line colour. All is ticked by default; ticking anything else unticks All, and unticking the last subject ticks All again.
- **Graph** (right card): one line per ticked subject. All draws two lines, spent and earned. A category matches across periods by name and kind; a period without it leaves a gap. A tag sums expense payments carrying it. A ticked category also shows each period's effective limit as a faint dashed stepped line. The current period's stretch is dashed with a hollow point. Hovering a period shows its name and each line's value. The legend names each line with its total over the periods on the chart.
- **Payments under the graph:** clicking a dot (the nearest dot in the clicked period) rings it and lists the recorded payments behind its figure in a card below the graph, oldest first: the day, the comment with its tag chips, the category (left out for a category's own line) and the amount, with a header giving the line, the period, the count and the total. All's spent dot lists every expense payment, its earned dot every income one; a tag's dot lists the expense payments carrying the tag, each once. The list is read-only. Clicking the same dot again or ✕ closes it, as does unticking the subject or picking a range that leaves the period out.
- **Range picker** (top right button): "All periods" or a from–to month range, by the month each period starts in.
- Period files that could not be read show the dashboard's warning banner above the cards ("View details" opens Settings), so a short chart is explained.
- Figures are raw per-period totals as recorded (no currency conversion, never per-day); periods that start after today are left out. The selection lives for the session only.
