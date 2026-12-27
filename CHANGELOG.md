# Changelog

All notable changes to **Flatplan** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Added
- Vaults: keep several named folders of period files and switch between them from the sidebar. Manage them under Settings → Vaults. The existing folder becomes the first vault automatically.
- Storage abstraction and a sync engine (local mirror, persisted change journal, newest-wins conflict handling with side files) preparing for remote vaults on GitLab, GitHub, WebDAV, S3 and Google Drive.
- "Edit Period" in the dashboard's period menu renames a period and moves its start date. Days another period starts on cannot be picked, and a date that moves the period past a neighbour shows a warning before saving.
- An "Over Budget" card on the dashboard, between Total Spent and Free Money, sums what each category has spent beyond its own limit. Only overshoots count, so a category under its limit no longer hides one over it. The subtitle counts the categories over limit, and the AI stats export states the same figure.
- Payment tags: write `#renovation` (or several tags) anywhere in a payment's comment. On the category screen the tags move out of the text and show as chips after it.
- A "Top tags" card on the dashboard lists the three most-spent tags of the period, each with its sum this period and across all periods. A payment with several tags counts in full under each.
- A Stats page (sidebar → Stats) graphs recorded spending and income period by period. Tick All, any category or any tag — several at once — and choose all periods or a from–to month range. A ticked category also shows its limit in each period as a stepped dashed line.
- On the Stats page, click a dot to list the payments behind it under the graph: date, comment with its tag chips, category and amount, oldest first. Click the dot again or ✕ to close the list. The legend shows each line's total over the periods on the chart.
- Gitea / Forgejo vaults: keep a vault in a folder of a Gitea or Forgejo repository, on a public server or an intranet one with a self-signed certificate, which is trusted once by its fingerprint. Sign in with an access token that has the write:repository permission; every sync is one commit.
- GitHub vaults: keep a vault in a folder of a github.com repository, with a fine-grained token the app helps you create.
- S3 vaults: keep a vault in a folder of a bucket on AWS S3, Cloudflare R2, Backblaze B2 or your own S3-compatible server (Garage, SeaweedFS and the like, with a self-signed certificate trusted once by its fingerprint). Enter the endpoint, region, bucket, folder and an access key: a key limited to that one bucket is enough, and FlatPlan never lists your other buckets. Before creating the vault, FlatPlan checks that the key may write and delete in the folder, and whether the server refuses a write over a change it has not seen; where it does not, the vault list says so. The secret key is kept in the system keychain.
- WebDAV vaults: keep a vault in a folder on Nextcloud or another WebDAV server, signed in with your user name and an app password; the form says where Nextcloud shows the folder's address and how to create the password. Before the first sync FlatPlan checks that the server refuses outdated writes, and a hidden marker file in the folder makes sure an empty or unmounted folder is never taken for an empty vault. A missing folder can be created from the form, and a self-signed certificate is trusted once by its fingerprint.
- Ticking a planned payment on the category screen asks how much was actually paid (or received, for an income), with the planned amount filled in: press Enter to keep it or type the real figure. That figure counts as this period's spending; the plan, and the next period's copy of it, stay as they were. A paid row whose amount differed from the plan shows both, e.g. "€600.00 paid €615.40".
- The AI stats export (current_stats.md) lists, by name, the categories beyond their limits: expense categories over budget ("Overspent (negative)") and income categories that brought in more than planned ("Income above plan (positive)"), each with how far beyond and a total. The same lists follow for each of the three previous periods, so the export shows whether overspending is shrinking or growing.
- For developers: tool/integration/run.sh starts real Gitea, Forgejo and (on request) GitLab servers in Docker and runs the sync providers against them. Its opt-in `github` target runs the GitHub provider against real github.com with your own tokens; it is not part of the default run or of `all`.
- For developers: the Publish to Microsoft Store workflow builds a release for the Store and uploads it as a draft or submits it. It is started by hand and replaces the Store step that failed at the end of every release.
- For developers: tool/integration/run.sh has opt-in S3 targets, `seaweedfs` and `garage` (`s3` for both, and part of `all`), which start those two S3-compatible servers in Docker and run the S3 provider against them.
- For developers: tool/integration/run.sh has an opt-in `webdav` target that starts Nextcloud and Apache httpd (`mod_dav`) in Docker and runs the WebDAV provider against them.
- FlatPlan speaks Russian, Ukrainian, Czech, Slovak, Polish, German, Italian, Georgian, Spanish, Brazilian Portuguese and Turkish as well as English. Pick one under Settings → Language, or keep System to follow the computer's language; the choice is remembered between launches. Material's own texts (date pickers, menus) follow the same language. The Stats page's search finds Turkish names whichever i is typed ("ısı" finds "Isınma").
- Settings → About links to the open-source licenses: those of the packages FlatPlan is built from and of its two bundled fonts.
- Releases include a macOS app as a `.dmg`, for macOS 12 or later. It is not notarized by Apple yet, so macOS asks you to allow its first start; the README says how.
- A vault folder that a sync client (Syncthing, Dropbox, Nextcloud, OneDrive, iCloud Drive and the like) or a text editor also writes is now safe to use. FlatPlan notices a period file changed outside the app within moments, or when its window regains focus, and shows the new version. A save made from an older version than the file now holds no longer writes over it: the newer version, by its `last_modified`, stays in the period's file and the other is kept beside it as `<name>.conflict-<date>.yaml`, and a message names that file.
- Copies of a period, whether a sync client made them (`… (conflicted copy …).yaml`, `….sync-conflict-….yaml`, `… (1).yaml`) or FlatPlan did (`.conflict-` files, in local and remote vaults alike), are recognised by the period they hold and announced: a banner on the dashboard counts them, and Settings lists each with its date, the file FlatPlan shows instead, and what to do. FlatPlan never deletes, renames or merges a copy.
- An edit that could not be saved (a read-only folder, a full disk, a vault folder that went away) is kept and saved again by itself, and the dashboard says so until it is. It survives a restart and a vault that cannot be opened.

### Changed
- "Change Folder" and "Reset to default folder" moved into the vault's edit form.
- In a narrow window (below about 980 px) the category screen puts planned payments above actual ones in a single scroll, instead of squeezing planned payments into a third of the width. Each list opens with its own band, gold for planned and teal for actual, and the band of the list you are in stays pinned to the top. The quick-add row stays at the bottom. Wider windows keep the two columns.
- In the AI stats export's category table, the "Over?" column of an income category above plan reads "extra" rather than "yes", so good news no longer looks like a warning.
- Period creation moved out of Settings: a "+ Next period" button under Today in the sidebar creates the first period of an empty vault or rolls the current one over. The dashboard's empty state opens the same dialog directly. The rollover dialog now says which period's categories and recurring planned payments carry over.
- On the category screen, a planned payment that is overdue in the current period shows its due day and clock icon in the same red as the dashboard tile's dot, so the list says which payment needs attention. Finished periods, paid payments and payments not yet due keep the muted grey.
- On the category screen, a daily-allowance category's figures are one budget scale instead of lines of text under the Remaining badge. The headline figures (safe per shop, per day left) stand on the left; beside them a bar splits the budget into spent, the reserve for small purchases and the money left for shops, cut into the shops still to come, with the limit marked. A second bar shows where the period lands at last period's pace. Each part appears only when there is data for it. In a narrow window the figures sit above the bars, and the scale scrolls away with the lists so the quick-add row keeps its room.
- A finished period's daily-allowance categories show how the period was paced, in red when spending ran ahead of plan, in place of a meaningless "/ day left": "averaged €35/day of €40/day planned" on the dashboard tile, and €35 averaged per day against €40 / day planned as the category screen's headline figure.
- The start date in the Create First Period and Generate Next Period dialogs, and a planned expense's exact date in its editor, read like "May 26, 2026" instead of "2026-5-26" or "26/5/2026", as in Edit Period.
- Dates and amounts on the budget screens, and dates on the vault screens, are formatted for the language chosen in Settings → Language. English reads as before.
- The first vault of a fresh install is named in the app language ("My budget" in English); existing vaults keep their names.
- The token expiry notice in the vault list reads like the app's other dates ("Token expires on Sep 19, 2026", "Token expired on Sep 1, 2026") instead of "2026-09-19".
- An amount being edited starts with the decimal separator of the app language ("1100,00" in German), and the limits in Manage Categories group their digits ("1,400 limit").
- Settings names a remote vault by its kind, "GitLab vault", "GitHub vault" or "Gitea / Forgejo vault", instead of the internal id ("gitlab vault").
- Long labels wrap instead of ending in "…": the dashboard's card titles, the Top tags title and column headers, the Stats page's subject list and the sidebar's "Next period" button. Each row of dashboard cards is as tall as its tallest card, so a title on two lines no longer leaves one card sticking out, and a Top tags title too long to sit beside its column headers goes above them. The category editor's type field is as wide as the fields above it. On the category screen, the budget scale's row labels get a column as wide as the longer of the two, so "Presupuesto" or "Prognóza" no longer breaks in the middle.
- Cyrillic and Georgian text, such as a period or category named in Russian, Ukrainian or Georgian, draws in Google Sans, chosen to sit well beside Outfit, instead of whichever font the system falls back to, and its lines are as tall as Latin ones. Georgian text no longer needs a Georgian font on the computer. Latin text and all digits stay in Outfit.
- In Settings → Vaults, a vault's location that a narrow window cuts short shows whole in a tooltip.
- Period files are written to a temporary file first and then renamed over the old one, so a sync client never picks up half a file. A copy of a period no longer hides it: the period loads from its main file, the one with the shortest name.
- A vault folder that is missing, or whose period files have all gone at once (a disk unplugged, a network share disconnected and its empty mount point left behind), shows the vault as unavailable instead of empty, with "Check again". Nothing is written into it meanwhile, and the vault comes back by itself when the folder does. A folder emptied on purpose can be used again with "Use this folder as it is".
- An old period file named after the period's id is no longer deleted when its period is saved under a newer name: beside the newer file it is a copy, and copies are kept.
- The sidebar keeps its list of periods on screen while they are read again, instead of showing a spinner each time.

### Fixed
- A category whose payments add up to exactly its limit no longer shows as over budget when the sum lands a fraction of a cent above it in floating point (0.10 + 0.20 against a limit of 0.30). Spending is now compared to the limit in whole cents, on the dashboard and in the AI stats export alike.
- Removing a remote vault while its sync was still running, also after switching to another vault, deleted the vault's local copy under the running sync, which could then delete from the server the files changed since the last sync. Removal now waits for every sync of the vault to finish, and a sync whose local copy is gone deletes nothing on the server.
- The app builds again on Flutter 3.50. `flutter pub get` failed because the SDK's `flutter_test` pins `test_api` 0.7.14 and with it analyzer 13, which freezed 3 cannot use: freezed moves to 4.0.1 and the Riverpod packages to 3.5 / 4.0.8 / 4.0.10, with the generated code rebuilt. Flutter 3.50 also deprecates `package:flutter/material.dart`, so the app and tests now import `package:material_ui`, and go_router moves to 18.2, the release that recognises its `MaterialApp`.
- Stats graph: amounts of six figures or more (250,000) no longer wrap onto two lines on the left axis; the axis widens to fit its longest label.
- The category screen's header no longer runs off the right edge in a narrow window (below roughly 850–950 px, depending on the category). "Spent / Limit" and the Remaining badge now wrap; the badge side takes at most half the header. A planned payment's due date drops to its own line when its row is too narrow to hold it beside the amount.
- Adding a payment on the category screen now scrolls the list all the way to it. With a list longer than the screen, it stopped one row short and the new payment stayed just out of view.
- Creating a period with the same name and start month as an existing one (for example a second "December" started in December), or a template with the same name as another, overwrote the existing period's file and lost its data. A new period now always gets a file of its own, numbered when the name is taken (`2026-12-december-2.yaml`). A save also checks that its file still holds the same period, so it no longer writes over another period that a sync pull put in that file, and a save made while the vault reloads no longer leaves a second copy of the period.
- A payment comment starting with `#` was erased on save, and a comment containing a double quote could make the whole period file unreadable. Such values are now quoted properly; files without them are written exactly as before.
- Counts read correctly in the singular: "1 day remaining" and a 1-day period's "1 day" on the dashboard, "1 of 1 category over limit", "from 1 past purchase" and "your last 1 period" on the category screen, and "1 planned expense" in Manage Categories, where they used to say "1 days", "1 categories", "1 past purchases", "1 periods" and "1 planned expense(s)". A shopping cadence that comes out at a whole number of days reads "one every day" or "one every 2 days" instead of "one every 1.0 days" or "one every 2.0 days". A typical purchase the budget affords daily reads "about one every day" on the dashboard.
- The category editor accepts a limit or threshold typed with a decimal comma (500,50). Before, such a value was dropped and an existing limit was erased.
- A vault wizard that cannot reach the server names the server once and says why: "Could not reach git.example.org: Connection refused". Gitea / Forgejo and GitLab used to show the address twice ("Could not reach https://git.example.org. Could not reach git.example.org: Connection refused") and GitHub only "Could not reach GitHub.", without the reason.
- A sync that keeps conflicting with the server no longer reads "Bad state: The remote kept changing during sync; will retry later."; the "Bad state: " is gone.
- A local folder whose access was refused (macOS) says so plainly, `FlatPlan could not open "/x": access was denied. Choose the folder again in the vault settings.`, where it used to quote the system's "FileSystemException".
- A GitLab server that answers an error with an empty message no longer leaves an empty line in the vault wizard; the wizard shows the HTTP status ("HTTP 500"), and the vault's status line reads "Sync failed: HTTP 500" where it read only "Sync failed".
- A vault wizard that meets a busy or rate-limited server (HTTP 429, 502, 503 or 504, or GitHub's rate limit) no longer says "will retry later", because the wizard does not retry: it reads "git.example.org answered 503. Try again in a moment." or "GitHub asked FlatPlan to slow down. Try again in a moment.". The sync status keeps "will retry later".
- A new period named in Russian, Ukrainian, Georgian or with accented Latin letters gets a readable file name: "Декабрь 2026" is saved as `2026-12-dekabr_2026.yaml` and "Září" as `2026-09-zari.yaml`. Those letters used to be dropped (`2026-12-2026.yaml`, `2026-09-z.yaml`). Files that already exist keep their names.
- Amounts can be typed with thousands separators, the way FlatPlan shows them: "1,234.50", "1.234,50" and "1 234,50" are the same amount in every language. Before, "1,000" was saved as 1, and typing "1.234,50" as a category's limit erased the limit. A single separator before three digits follows the app language: "1,000" is a thousand in English, "1.000" in German.
- An amount field whose text is no number says so ("Enter a number, e.g. 1,234.50"). The category editor used to save such a text as "no limit", and the other fields ignored it without a word. A field with an error, here and in the vault forms, is outlined in red.
- A payment typed as "Infinity" or "1e999" was saved, and the vault's periods no longer loaded. Such texts, and exponents like "1e3", are no longer read as amounts.
- Saving a category or planned expense without touching its amounts no longer rounds them (a big-purchase threshold of 75.50 became 76, a limit of 33.333 became 33.33).
- A period file with a missing or wrong field says which one, and on which line, in Settings (`line 9: missing field "name"`, `line 5: invalid field "start_date": Invalid date format`), where it used to show "type 'Null' is not a subtype of type 'String' in type cast".
- Two devices editing the same period through a synced folder no longer lose one device's change. Before, the second save wrote over the first, and a sync client's copy of the file showed up as a duplicate period or hid it.
- A category or planned expense dialog saves only the fields changed in it, so a payment or limit another device added while it was open is kept, and a dialog for a category removed elsewhere changes nothing and says so. Before, it wrote back the category as it was when the dialog opened.
- An edit made less than half a second before closing the window, leaving the category screen, switching to another app or switching vaults is saved; it used to be lost.
- Two save conflicts on the same file within a minute keep both side files; the second used to overwrite the first, in remote vaults too.
- Creating or rolling over a period in a vault that refuses the write no longer says "created": the dashboard says the period is not saved yet, and FlatPlan saves it when the vault takes it. In a vault that cannot be opened, the app says the period was not created and why, where the dashboard turned into an endless spinner.
- On Windows, the path of an unreadable period file reads with backslashes only (`C:\Budget\2026-12-december.yaml`), where it ended in a forward slash before the file name.
- An edit made just before switching away from a remote vault goes out with the vault's last push; it used to wait until the vault was opened again. One made just before removing a vault, or while a remote vault's removal pushes, is saved first, and in a remote vault pushed; it used to be dropped with the vault's local copy. A category or planned expense dialog saved without touching an amount keeps the stored amount whole, even past the six decimals the field shows, so a change another device made to it meanwhile is kept.
- A server that answers a sync or a connection check without end, because it is broken or hostile, could fill the computer's memory with GitLab, Gitea / Forgejo, GitHub and S3 vaults. FlatPlan now stops reading an answer that is far larger than anything such a server has reason to send, closes the connection and says the answer was unexpected, or names the file that is too large, as WebDAV vaults did already. The limits are far above what a budget needs: a git vault's folder may still hold other text files of up to 100 MB each.
- A GitLab server that describes a folder's next page in a way FlatPlan cannot follow ended the file list there, and the files after it disappeared from the app until a later sync. The sync now stops with an error and keeps every file.
- Translations caught up for all eleven languages: S3 and WebDAV vaults, copies of a period, edits not saved yet and a vault folder that went away now show in the chosen language; they were in English.
- On the S3 form, the choice of addressing has a line of its own and the hint under Folder wraps, so neither is cut short in a narrow window.
- The note above the list of period copies no longer tells the owner of an S3 or WebDAV vault to delete a copy "from the repository": it names the vault's folder on the server.
- The access token of a GitLab vault is only ever sent to the server the vault is set up with. When that server redirected FlatPlan to another address, the token went there too, even to another host or over plain http. FlatPlan now follows a redirect only on the same server (the same scheme, host and port), as for a project that moved, and otherwise stops and names the address the server points to. If that is where your GitLab is now, add the vault again with the new server address. A self-hosted GitLab that hands out project logos from a separate storage server shows initials in the project list instead.
- An income category's planned payments are called incomes everywhere: the dialog that adds or edits one ("New Planned Income"), its messages, the question before removing one, the dots on the dashboard tile ("Planned Income: received") and the warning when they add up to more than the expected amount. They used to say "planned expense", and the warning spoke of a limit. The dialog asks for an "Expected Date" instead of a due date, the quick-add row for a "Comment / Source" instead of a merchant, and the Stats graph's tooltip says "expected" where it said "limit".
- An income category no longer has a daily allowance. The category dialog hides the Daily Allowance switch and the big-purchase threshold while the type is Income, and saves an income without them. An income that a period file already holds with a daily allowance is shown as any other income: no "/ day left", "safe per shop" or overspending trend on the dashboard tile, no budget scale on the category screen, and "no" in the AI stats export's "Daily Allow." column.
- In Slovak the month range on the Stats page names its months ("máj 2026") instead of numbering them ("5/2026").
- An expense category with a limit of 0 (a "no-buy" category) shows its overspending like any other: once something is spent, the dashboard tile's bar is full and red, and so is the Remaining badge on the category screen. The bar used to stay empty and the badge gold, although the Over Budget card already counted the category.
- An unpaid planned payment due on a day of the month stays overdue when the calendar month turns inside the period. In a period from 20 December, a payment due on the 25th lost its red mark on 1 January, because FlatPlan moved it to 25 January. The due date is now the first such day from the period's start, whatever today is, on the dashboard, the category screen and in the AI stats export. A payment due on the day the period starts is no longer moved a month ahead, and the 31st in a shorter month is that month's last day (28 February, where it was 3 March).

### Planned
- Multi-currency support
- Improved charts and visualisations
- Data export (CSV / PDF)

---

## [1.0.2] — 2026-03-15

### Fixed
- Fixed initial folder path generation for cold start. Resolved an issue where the `flatplan` folder was duplicated in the application support directory pathway (e.g. `c:\Users\{user}\AppData\Roaming\felements\flatplan/flatplan/periods`) by correctly using the platform-specific separator and ignoring the redundant folder creation.

---

## [1.0.1] — 2026-03-12

### Fixed
- Default data directory now uses the system application-support folder instead of the executable's parent directory. Fixes `PathAccessException` crash on MSIX-packaged Windows builds (Microsoft Store).

---

## [1.0.0] — 2026-03-07

### Added
- Initial public release 🎉
- Local YAML file storage — one file per budget period.
- Dashboard view with Plan vs. Fact summary cards.
- Category management with spending limits and heat indicators.
- Planned expense entry with optional due dates.
- Fact expense recording per category.
- Period rollover — copy previous period's plan to a new one.
- Cold-start bootstrap for first-time users.
- Daily allowance calculation ("free-to-spend per day").
- Custom data folder via Settings (file picker).
- Dark and light theme support with the Outfit typeface.
- Desktop targets: **Linux**, **macOS**, **Windows**.

---

[Unreleased]: https://github.com/felements/flatplan/compare/v1.0.2...HEAD
[1.0.2]: https://github.com/felements/flatplan/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/felements/flatplan/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/felements/flatplan/releases/tag/v1.0.0
