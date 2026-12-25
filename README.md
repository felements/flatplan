# Flatplan

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/felements/flatplan/actions/workflows/ci.yml/badge.svg)](https://github.com/felements/flatplan/actions/workflows/ci.yml)
[![Latest Release](https://img.shields.io/github/v/release/felements/flatplan)](https://github.com/felements/flatplan/releases)

> Your financial planning in "flat" files. Simple, private, and fully under your control.

<img src="doc/dashboard.png" alt="Main Screen" width="800"/>



## 💡 What is Flatplan?

**Flatplan** is a desktop personal budgeting application designed for those who value **simplicity, privacy, and full control** over their data.

Unlike most financial apps, Flatplan **does not use cloud services or proprietary databases**. Instead, your entire financial life—plans, categories, and expenses—is stored in **human-readable YAML files** directly in a folder on your computer.

It implements the time-tested **"Plan vs. Fact"** (or "envelope") budgeting method without the bloat of double-entry accounting. It's the perfect solution for developers, tech-savvy users, and anyone who prefers to manage their data like they manage their configs: transparently, and optionally, with Git, Syncthing, or any other tool.

## 🏛️ Your Data, Your Storage

Flatplan is built on a few key principles:

1.  **💻 You Own Your Data.** Your budget lives in plain files in a place you choose: a folder on your device, or your own private storage such as a Git repository, a WebDAV server, or an S3 bucket. FlatPlan runs no server of its own and never sees your data.
2.  **✨ Total Transparency:** By using YAML, you can view (and even edit) your data in a plain text editor at any time.
3.  **🔄 Sync Freedom.** Keep it local and sync with **Git**, **Syncthing** or **Dropbox** as you do today: FlatPlan notices files changed underneath it, never writes over a newer version (the other one is kept as a `.conflict-` file), and recognises and points out a sync client's copies. Or point FlatPlan straight at your private storage. GitLab vaults (gitlab.com or your own instance), Gitea / Forgejo vaults (a public server or your own, even with a self-signed certificate), GitHub vaults (a folder of a repository on github.com), S3 vaults (a folder of a bucket on AWS S3, Cloudflare R2, Backblaze B2 or your own S3-compatible server) and WebDAV vaults (a folder on Nextcloud or another WebDAV server) work now; others are on the roadmap.
4.  **🔒 Private by Default:** The app requires no registration, does not connect to your bank accounts, and sends no "anonymous" telemetry.

## ✨ Key Features

* **🗂️ File-Based:** All data is stored in human-readable `.yaml` files. One period = one file.
* **🧠 Simple Method:** Focuses on **"Plan vs. Fact"**—compare your planned spending against your actuals.
* **🚫 No Accounting:** No double-entry, debits, or credits required. This is budgeting, not accounting.
* **🗓️ Custom Periods:** Set any period length and start date you want (e.g., from the 25th of one month to the 24th of the next).
* **🧾 Categories & Limits:** Create categories with spending limits or list planned itemized expenses.
* **📊 Simple Stats:**
    * Totals: Plan vs. Fact (Income & Expenses).
    * "Heat" indicator for categories (turns red on overspending).
    * Calculates remaining "free-to-spend" money per day until the period ends.
* **📤 Copy Plan:** Roll over the previous period's plan to a new one — no need to start from scratch.
* **📋 Budget Templates** *(planned)*: Define a reusable master template that seeds every new period automatically.

## 🎯 Who is this for?

* **Developers, sysadmins,** and other tech-savvy users who love keeping configs in text files.
* **Privacy advocates** who don't trust cloud services with their financial data.
* People who like the **method of YNAB** ("envelope budgeting") but dislike its **implementation** (cloud, subscription, bank-linking).
* Users who tried **Ledger/hledger/Beancount** (Plain Text Accounting) but found them too complex (double-entry) for simple personal budgeting.

## ❌ Who is this *NOT* for?

Flatplan is **not** for you if you are looking for:

* Automatic syncing with your bank accounts.
* A cloud-first app with a native mobile client out of the box.
* Complex, double-entry accounting to track assets and liabilities.

## ⚙️ How It Works (Storage Concept)

Flatplan doesn't use a database. Your entire setup lives in a **vault**: a named folder of period files. Keep several vaults (home, a side project, a shared household) and switch between them from the sidebar.

* `2025-10-october.yaml`: The data file for October 2025. Holds your **planned** amounts for the month and a column for your **actual** spending.
* `2025-11-november.yaml`: The data file for November 2025, rolled over from October's plan.
* ...and so on.

> 🔜 **Planned:** A persistent `template.yaml` — a reusable master template that seeds every new period automatically instead of copying from the previous one.

## 🚀 Getting Started

1.  **Download** the latest release from the [Releases](https://github.com/felements/flatplan/releases) page: `.dmg` for macOS 12 or later, `.zip` or `.msix` for Windows, `.deb` or `.tar.gz` for Linux.
2.  **Run** the application. On macOS, see [First start on macOS](#first-start-on-macos).
3.  **Create your first period** — the app guides you through a cold-start wizard to add your budget categories.
4.  **Record your planned expenses** and start tracking actuals against them!
5.  At the end of the month, **roll over** to a new period with one click — your categories and plan carry over automatically.

### First start on macOS

The app is not notarized by Apple yet, so macOS blocks it until you allow it:

1.  Open the `.dmg` and drag **flatplan** to **Applications**.
2.  Open flatplan. macOS says it could not verify the app; close that message without moving the app to the Trash.
3.  Go to **System Settings → Privacy & Security** (on macOS 12, **System Preferences → Security & Privacy**), find the message about flatplan and click **Open Anyway**.

macOS may ask for this again after an update.

## 🤝 Contributing

We welcome all ideas and merge requests! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for the full guide.

- 🐛 [Open a Bug Report](https://github.com/felements/flatplan/issues/new?template=bug_report.md)
- 💡 [Request a Feature](https://github.com/felements/flatplan/issues/new?template=feature_request.md)

## ⚖️ License

This project is distributed under the MIT License. See the [`LICENSE`](LICENSE) file for details.

---

<a href="https://www.flaticon.com/free-icons/budget" title="budget icons">Budget icons created by Freepik - Flaticon</a>
