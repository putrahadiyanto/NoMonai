# NoMonai — Product Spec

> Status: V2 design contract · Last updated: 2027-01-01
>
> Source of truth for product scope. Accounting behavior is defined in [`domain-model.md`](./domain-model.md). Screen details live in [screen specifications](#6-first-release).

## 1. Overview

**NoMonai** is a local-first personal finance ledger for people who want their money records to be accurate, private, and understandable. It is not a budgeting game, a bank aggregator, or a subscription dashboard. It is a personal general ledger with a calm, mobile-first interface.

The product's core promise:

> Every rupiah is recorded once, balanced twice, and stays on your device.

NoMonai makes double-entry accounting feel natural without teaching accounting jargon. The user sees accounts, categories, transactions, and debts. Under the hood, every transaction is a balanced journal entry with an audit trail.

### One-sentence positioning

A private, double-entry money ledger that shows what you own, what you owe, and where it went.

## 2. Problem and insight

### Problem

Most personal finance apps optimize for categorization and budgets, not accuracy:

- Transfers get counted as income or expenses.
- Debt and receivables disappear into vague "other" categories.
- Balances are reconstructed from a single number, so errors compound silently.
- Data is often cloud-hosted, account-bound, and difficult to export.
- The UI hides the accounting structure, so users cannot tell why net worth changed.

### Insight

People trust numbers when they can see the structure behind them. A ledger with explicit accounts, balanced entries, and a visible audit trail is easier to trust than a pile of categorized transactions. If the structure is presented calmly, users do not need accounting knowledge to benefit from it.

### Product bet

A local-first double-entry ledger with a simple mobile UI can be both more trustworthy and less work than a typical budgeting app, especially for people who lend, borrow, and move money between accounts.

## 3. Product principles

1. **Ledger first, budget later.** Accuracy and balance come before envelopes, goals, or insights.
2. **Calm over clever.** The UI reads like a bank statement: neutral chrome, conventional green/red semantics, no ornament.
3. **Explicit accounting, plain language.** Users see "Owed to Me" and "I Owe", not "accounts receivable" and "accounts payable". The ledger impact is still visible in details.
4. **Local-first by default.** No sign-up, no sync, no network permission required for core use. The user owns the database.
5. **Automation assists, never silently edits.** Future parsers propose entries; the user confirms. No background mutation of the ledger.
6. **Immutable history.** Corrections are visible. Nothing is quietly overwritten.
7. **One primary action per screen.** No competing save buttons, no ambiguous next steps.
8. **Accessible by construction.** Minimum 44px targets, readable contrast, signs plus color, text scaling.

## 4. Personas

### 4.1 Rina — the meticulous freelancer

- 29, freelance designer, 2 bank accounts, 1 e-wallet, 1 credit card.
- Lends money to friends and splits bills; frequently loses track of who owes what.
- Wants a clean record for taxes and personal clarity, but does not want accounting software.
- Cares about: accurate balances, exportable data, fast entry, clear receivables.
- Frustration: transfers inflate her "income" in other apps; debt is buried in notes.

### 4.2 Budi — the privacy-conscious professional

- 35, salaried, uses one main account and a credit card.
- Refuses to link bank accounts or create yet another cloud account.
- Wants a local app that works offline and does not phone home.
- Cares about: privacy, no sign-up, reliable backup/export, simple net-worth view.
- Frustration: finance apps require bank credentials or cloud sync.

### 4.3 Sari — the household CFO

- 41, manages household spending and shared expenses.
- Tracks who paid for what, who owes whom, and monthly cashflow.
- Wants a quick overview before paying bills and a clear "settle" action.
- Cares about: debts, due dates, monthly totals, low-friction entry.
- Frustration: spreadsheets get stale; apps treat shared expenses as a separate product.

### 4.4 Primary persona

Rina is the primary design target. Budi validates the privacy/local-first constraints. Sari validates the debts and household use cases.

## 5. Jobs to be done

When I open the app, I want to:

1. See my net worth and what changed this month, so I know where I stand.
2. Record an expense, income, transfer, or debt in under 20 seconds.
3. See all my transactions grouped by day, filtered by type, and searchable.
4. Open one transaction and understand its ledger impact, category, account, and audit reference.
5. Track who owes me and whom I owe, with due dates and reviewed full or partial payments.
6. See each account's balance and this month's in/out flows.
7. Export my ledger as CSV for analysis in another tool.
8. Trust that my data stays on my device.

## 6. First release

Each feature links to its screen specification. Apply the [shared navigation and state rules](design-system.md#shared-navigation) across features. Prototype links illustrate selected paths only.

The first release is for personal use on Android and runs entirely offline. Distribute a signed APK directly. Play Store publication is undecided and outside the release scope. Use English copy and whole rupiah. The [frame index](figcraft-index.md) includes future explorations. Hide deferred actions and empty settings sections in release builds.

| Feature | Required behavior |
|---|---|
| [Home](screens/dashboard.md) | Empty first run, create account, monthly net worth, trends, cashflow, recent activity and quick actions |
| [Transactions](screens/transactions.md) | Search, filters, calendar and range selection, daily totals and recovery states |
| [Entry](screens/add-transaction.md) | Expense, income, transfer and debt, including calculator, pickers, receipt and editing without duplication |
| [Details](screens/transaction-details.md) | Readable summary, fee breakdown, optional ledger disclosure, receipt viewer, edit, delete and undo where eligible |
| [Accounts](screens/accounts.md) | Indonesian bank and wallet marks, cash, liabilities, movements, pinning, ordering, editing, archive and restore |
| [Debts](screens/debts.md) | People, directions, due dates, payment history, full and partial payments, review and reversal |
| [Settings](screens/settings.md) | Balance privacy, fixed IDR, two-level categories, CSV export, manual and opt-in automatic encrypted local backups, offline restore, optional native app lock, privacy and app information |

## 7. Later phases

Cloud backup and provider integrations are deferred. NoMonai makes no network calls for backup or recovery in the first release. Manual reconciliation adjustments, debt offsets and local reminders are concepts. Their screens document intended behavior for future work. Do not request their permissions or enable their posting types at launch. Reports, OCR, automation, sync, banking integrations, budgets and multi-currency remain outside launch scope.

## 8. Critical journeys

1. Start with an empty Home. Create an account manually and record any opening balance through the ledger. No login or bank connection.
2. Pick an action from the center plus. Enter the amount, select references, review and save once. Return to updated balances and history.
3. Move Rp200.000 with Rp1.000 biaya admin. Show Rp201.000 leaving and Rp200.000 arriving before save and in details. Only the fee counts as spending.
4. Record a loan, accept a partial payment, inspect the remaining amount, settle the rest and reverse one selected payment. Preserve unrelated payments.
5. Find and correct a transaction. Preserve audit history and refresh all affected views. Export the journal locally.

## 9. Release gates

Apply the [domain examples](domain-model.md), [screen states](design-system.md#required-states) and [release checklist](roadmap.md). Reject fractional postings. For Rp10.000 ÷ 3, show Rp3.333 with Rp1 remaining and require an explicit whole amount. No rounding or automatic remainder allocation.

## 10. Non-functional requirements

### 10.1 Privacy and security

- No network permission required for core functionality.
- No analytics, crash reporting, ads, or telemetry SDKs in MVP.
- No remote fonts or assets. Bundle Inter and Material Symbols.
- Database and receipts live in the app sandbox.
- Exclude live app files from automatic OS backups and device transfer. Offer portable password-protected backups from launch.
- Encrypt the local ledger from first launch with a device-protected key. No separate database password. If the key is unavailable, preserve the ledger and block access. Explain the risk of permanent key loss. Encrypt each imported receipt separately. Warn that exported CSV is plaintext.
- Always conceal financial content in the app switcher. Allow foreground screenshots by default. Offer optional system app lock without an app PIN.
- No secrets in the repository. No sample data that resembles real personal data.

### 10.2 Performance

- Cold start to first frame: under 2 seconds on a mid-range Android device.
- Add-transaction save: under 300ms for a normal ledger size.
- List scrolling: 60fps with 1,000 transactions.
- Dashboard aggregate query: under 100ms with 10,000 transactions and indexed queries.
- No jank from image decoding; receipt thumbnails are bounded.

### 10.3 Reliability

- All multi-table writes are atomic.
- The ledger must never be left unbalanced.
- A debug integrity checker validates balances and debt reconciliation on startup and in tests.
- App survives process death without losing committed data.
- Database migrations are additive and tested.

### 10.4 Accessibility

- Minimum 44×44 tap targets.
- Contrast: body text at least 4.5:1.
- Signs and labels accompany color.
- Text scale up to 1.3× without clipping or overflow.
- Icon-only buttons have semantic labels.
- Screen-reader order follows visual order.
- No motion required to understand state.

### 10.5 Compatibility

- Android 8.0 (API 26) and above.
- iOS is deferred until build and device testing are available. Revisit its minimum OS version then.
- Portrait orientation only in MVP.
- Content max width 480px on larger screens, centered.
- IDR, English only in MVP.

## 11. Success metrics

For a local-first app without telemetry, success is measured through user testing and opt-in feedback, not analytics.

| Metric | Target |
|---|---|
| Time to add a basic expense | ≤ 20 seconds |
| Unbalanced transactions in test suite | 0 |
| Crash-free sessions in internal testing | ≥ 99% |
| Users who can explain net worth after 5 minutes | ≥ 90% in usability tests |
| Tasks completed without help: add expense, transfer, lend, settle | ≥ 90% |
| CSV export success | 100% in test matrix |
| Accessibility audit issues (blocking) | 0 |
| Design-token violations (raw hex in widgets) | 0 |
