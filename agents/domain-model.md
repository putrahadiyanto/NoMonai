# NoMonai — Domain Model

> Status: V2 design contract · Last updated: 2027-01-01
>
> Source of truth for accounting behavior, entities, transaction recipes, and formulas. If code and this document disagree, follow this document and resolve discrepancies here.

## 1. Purpose

NoMonai is a double-entry ledger. This document defines:

- What an account, transaction, entry, debt item, and counterparty are.
- How each user action maps to balanced ledger entries.
- How balances, net worth, cashflow, and debt statuses are calculated.
- What may be edited, voided, or replaced.
- Which invariants must always hold.

Implementations MUST use these rules. Do not invent a shortcut that bypasses the ledger.

## 2. Accounting primitives

### 2.1 Debits and credits

Every transaction consists of two or more ledger entries. For each transaction:

```
sum(debits) == sum(credits)
```

An entry has exactly one side: a positive debit or a positive credit, never both and never zero.

### 2.2 Account types and normal balances

| Type | Normal balance | Increases with | Decreases with | UI meaning |
|---|---|---|---|---|
| Asset | Debit | Debit | Credit | Cash, bank, e-wallet, receivables |
| Liability | Credit | Credit | Debit | Credit card, loan, payables |
| Income | Credit | Credit | Debit | Salary, freelance, interest |
| Expense | Debit | Debit | Credit | Food, transport, bills |
| Equity | Credit | Credit | Debit | Opening balance equity |

`rawBalance = sum(debits) − sum(credits)` for an account, excluding voided transactions and respecting the as-of date.

Display balance:

| Type | Display balance |
|---|---|
| Asset | `rawBalance` (positive means money available) |
| Expense | `rawBalance` (positive means spent) |
| Liability | `−rawBalance` (positive magnitude means owed; UI renders it with a leading `-`) |
| Income | `−rawBalance` (positive means earned) |
| Equity | `−rawBalance` |

### 2.3 Sign conventions in the UI

| Transaction type | UI sign | Color |
|---|---|---|
| Expense | `−Rp` | Error red `#BA1A1A` |
| Income | `+Rp` | Secondary green `#196C40` |
| Transfer | No sign | `onSurfaceVariant` neutral |
| Debt lending (Owed to Me) | No sign | Neutral |
| Debt borrowing (I Owe) | No sign | Neutral |
| Debt settlement received | `+Rp` | Green |
| Debt settlement paid | `−Rp` | Red |
| Opening balance | No sign | Neutral |

Rationale: transfers and debt principal move value between balance-sheet accounts. They are not income or expenses. Only settlements change cash direction and are signed.

### 2.4 Money

IDR only. The app's integer accounting unit is one whole rupiah. Fields ending in _minor use scale 0. Rp46.900 is stored as 46900. A dot groups thousands. Do not multiply by 100 or relabel a foreign ledger. Check arithmetic and aggregates for overflow. Display percentages never feed postings.

### 2.5 Dates and times

- `occurred_at`: UTC instant of the transaction.
- `occurred_local_date`: local calendar date at creation, `YYYY-MM-DD`. Used for day grouping and month filters. It is recorded once and does not change if the device timezone changes.
- `due_date`: local calendar date, `YYYY-MM-DD`, no time. Nullable for debts.
- Store creation, update and void timestamps in UTC epoch milliseconds.
- Month boundaries use the local timezone. Convert the local end-of-month instant to UTC for queries.
- "Today" and "overdue" comparisons use the local calendar date.

### 2.6 Identifiers

- Primary keys: opaque text UUIDs. Prefer UUID v7 (time-ordered) when the package supports it; otherwise UUID v4.
- `entry_number`: sequential positive integer, unique, used only for display (`DBL-ENTRY #8402`).
- `audit_ref`: human-readable reference, unique, format `tx_yyyyMMdd_HHmmss` in local time. On collision append `_2`, `_3`, etc. Display only; never use as a foreign key.

## 3. Entity model

```mermaid
erDiagram
    LEDGER_ACCOUNTS ||--o{ LEDGER_ENTRIES : "receives"
    TRANSACTIONS ||--|{ LEDGER_ENTRIES : "contains"
    TRANSACTIONS ||--o| RECEIPTS : "has"
    COUNTERPARTIES ||--o{ DEBT_ITEMS : "is owed by"
    TRANSACTIONS ||--o{ DEBT_ITEMS : "opens"
    TRANSACTIONS ||--o{ DEBT_ALLOCATIONS : "funds"
    DEBT_ITEMS ||--o{ DEBT_ALLOCATIONS : "receives"

    LEDGER_ACCOUNTS {
        text id PK
        text name
        text type
        text subtype
        text icon
        text parent_id FK
        bool is_system
        bool is_archived
        int sort_order
        text currency
    }

    TRANSACTIONS {
        text id PK
        int entry_number
        text type
        int occurred_at
        text occurred_local_date
        text title
        text notes
        int amount_minor
        text currency
        text status
        text audit_ref
        text replaces_transaction_id FK
        int created_at
        int updated_at
        int voided_at
    }

    LEDGER_ENTRIES {
        text id PK
        text transaction_id FK
        text ledger_account_id FK
        text role
        int debit_minor
        int credit_minor
        text memo
    }

    DEBT_ITEMS {
        text id PK
        text counterparty_id FK
        text direction
        text description
        int amount_minor
        text due_date
        text status
        text opened_transaction_id FK
    }

    DEBT_ALLOCATIONS {
        text transaction_id FK
        text debt_item_id FK
        int amount_minor
    }

    COUNTERPARTIES {
        text id PK
        text name
        text initials
        text note
        bool is_archived
    }

    RECEIPTS {
        text id PK
        text transaction_id FK
        text file_name
        text stored_path
        int size_bytes
        text mime_type
        text ocr_status
    }
```

### 3.1 LedgerAccount

One table for every account in the chart of accounts, including system accounts.

| Field | Type | Notes |
|---|---|---|
| `id` | text | UUID |
| `name` | text | 1–40 chars, unique case-insensitive among active accounts of the same type |
| `type` | text | `asset`, `liability`, `income`, `expense`, `equity` |
| `subtype` | text | `checking`, `savings`, `cash`, `ewallet`, `credit_card`, `loan`, `receivable`, `payable`, `equity`, `fee`, `expense_category`, `income_category`, `other` |
| `icon` | text | Material Symbols name from the curated set |
| `parent_id` | text? | Optional same-type root category, maximum two levels |
| `institution_key` | text? | Local logo identifier |
| `last_four` | text? | Optional four digits |
| `is_pinned` | bool | Pinned within group |
| `is_system` | bool | System accounts are hidden from user account/category management |
| `is_archived` | bool | Hidden from pickers and active lists; still included in reports |
| `sort_order` | int | Display order |
| `currency` | text | `IDR` in MVP |
| `created_at` | int | UTC epoch millis |
| `updated_at` | int | UTC epoch millis |

System accounts seeded on first run:

| Name | Type | Subtype | Purpose |
|---|---|---|---|
| Accounts Receivable | asset | receivable | Ledger counterpart for money owed to the user |
| Accounts Payable | liability | payable | Ledger counterpart for money the user owes |
| Opening Balance Equity | equity | equity | Counterpart for opening balances |
| Biaya admin | expense | fee | sys-fee, transfer fees |
| Adjustment Equity | equity | equity | sys-adjustment, later reconciliation only |

User-facing accounts are `type in (asset, liability) AND is_system = false`.
User-facing categories are `type in (income, expense) AND is_system = false`.

### 3.2 Transaction

| Field | Type | Notes |
|---|---|---|
| `id` | text | UUID |
| `entry_number` | int | Sequential, unique, display only |
| `type` | text | See recipes below |
| `occurred_at` | int | UTC epoch millis |
| `occurred_local_date` | text | `YYYY-MM-DD` local date at creation |
| `title` | text | 1–80 chars; payee/description shown in lists and details |
| `notes` | text? | Optional free text |
| `amount_minor` | int | Positive magnitude in whole rupiah |
| `currency` | text | `IDR` |
| `status` | text | `cleared`, `reconciled`, `voided` |
| `audit_ref` | text | Unique display reference |
| `transfer_method` | text? | Transfer method only |
| `adjustment_reason` | text? | Required for later reconciliation |
| `replaces_transaction_id` | text? | Set when this entry replaces a voided one |
| `created_at` | int | UTC epoch millis |
| `updated_at` | int | UTC epoch millis |
| `voided_at` | int? | Set when status becomes `voided` |

Status semantics:

- `cleared`: posted to the ledger and included in reports. Default for new manual entries.
- `reconciled`: verified against an external statement. Only seed/imported data in MVP.
- `voided`: excluded from all reports and lists. Kept for audit.

### 3.3 LedgerEntry

| Field | Type | Notes |
|---|---|---|
| `id` | text | UUID |
| `transaction_id` | text | FK to transactions |
| `ledger_account_id` | text | FK to ledger_accounts |
| `role` | text | `primary`, `counter`, `category`, `receivable`, `payable`, `equity`, `fee` |
| `debit_minor` | int | ≥ 0; exactly one of debit/credit is positive |
| `credit_minor` | int | ≥ 0 |
| `memo` | text? | Optional line memo |

Role semantics:

| Role | Meaning |
|---|---|
| `primary` | The main user account involved (account for expense/income, source for transfer/lending, destination for borrowing, asset account for settlement) |
| `counter` | The destination account in a transfer |
| `category` | The income/expense category account |
| `receivable` | The system Accounts Receivable account |
| `payable` | The system Accounts Payable account |
| `equity` | Opening or adjustment equity |
| `fee` | Biaya admin expense |

### 3.4 Counterparty

| Field | Type | Notes |
|---|---|---|
| `id` | text | UUID |
| `name` | text | 1–60 chars, unique case-insensitive among active counterparties |
| `phone` | text? | Optional local contact detail |
| `initials` | text | Derived from the first letters of up to two words, uppercase, max 2 chars |
| `note` | text? | Optional |
| `is_archived` | bool | Hidden from pickers; historical debts remain |
| `created_at` | int | UTC epoch millis |
| `updated_at` | int | UTC epoch millis |

### 3.5 DebtItem

| Field | Type | Notes |
|---|---|---|
| `id` | text | UUID |
| `counterparty_id` | text | FK |
| `direction` | text | `receivable` (owed to me) or `payable` (I owe) |
| `description` | text | 1–80 chars, e.g. "Dinner" |
| `amount_minor` | int | Positive magnitude |
| `due_date` | text? | `YYYY-MM-DD`; nullable |
| `status` | text | `open`, `settled`, `voided` |
| `opened_transaction_id` | text | FK to the lending/borrowing transaction |
| `opened_at` | int | UTC epoch millis copied from the principal transaction's `occurred_at` |
| `created_at` | int | UTC epoch millis |
| `updated_at` | int | UTC epoch millis |

Each principal creates one item. Each allocation links a payment to an item and stores a positive IDR amount. Payments and items have a many-to-many relationship. Current status is a projection. Derive completion time from active allocations. See §6.

### 3.6 Receipt

| Field | Type | Notes |
|---|---|---|
| `id` | text | UUID |
| `transaction_id` | text | FK, unique; one receipt per transaction in MVP |
| `file_name` | text | Original name, sanitized |
| `stored_path` | text | Relative path inside the app support directory |
| `size_bytes` | int | Max 10 MB |
| `mime_type` | text | `image/jpeg`, `image/png`, `image/heic`, `application/pdf` |
| `ocr_status` | text | `none` in MVP; `verified`/`failed` post-MVP |
| `created_at` | int | UTC epoch millis |

### 3.7 AppSettings

Singleton row (`id = 1`):

| Field | Type | Default |
|---|---|---|
| `hide_balances` | bool | false |
| `base_currency` | text | `IDR` |
| `share_to_save` | bool | `false` (post-MVP) |
| `parse_notifications` | bool | `false` (post-MVP) |
| `last_reconciled_at` | int? | null |
| `created_at` | int | now |
| `updated_at` | int | now |

## 4. Transaction recipes

`amount` below is `amount_minor`.

| UI type | DB `type` | Debit | Credit | Side effects |
|---|---|---|---|---|
| Expense | `expense` | Expense category | Primary account (asset or liability) | None |
| Income | `income` | Primary asset account | Income category | None |
| Transfer | `transfer` | Destination P and optional fee F | Source P + F | One transfer, see §4.1 |
| Debt — Owed to Me | `debt_lending` | Accounts Receivable (`receivable`) | Primary asset account | Create open `receivable` debt item |
| Debt — I Owe | `debt_borrowing` | Primary asset account | Accounts Payable (`payable`) | Create open `payable` debt item |
| Settle receivable | `debt_settlement_receivable` | Primary asset account | Accounts Receivable (`receivable`) | Allocate to receivable items |
| Settle payable | `debt_settlement_payable` | Accounts Payable (`payable`) | Primary asset account | Allocate to payable items |
| Opening balance — asset | `opening_balance` | Primary asset account | Opening Balance Equity (`equity`) | None |
| Opening balance — liability | `opening_balance` | Opening Balance Equity (`equity`) | Primary liability account | None |
| Offset (later) | debt_offset | Accounts Payable | Accounts Receivable | Equal allocation totals per direction |
| Reconciliation (later) | adjustment | Account if raw balance rises, adjustment equity otherwise | Opposite side | Required reason, no cashflow |

### 4.1 Posting constraints

- Expense credits a user asset or liability. Income debits an asset. Transfers require distinct active user accounts. A card payment debits the liability. Debt funding and repayment require an asset.
- Record one transfer for principal P > 0 and fee F ≥ 0. Debit destination P, debit system Biaya admin expense F only when F > 0 (role fee), credit source P + F. The header amount is P. Derive F from the fee leg. The source bears the fee. Never reduce the amount received. No user category is required.
- All other recipes use two entries with each side equal to the header amount. Reject imbalance or unexpected legs. Edit, void and undo the entire posting atomically.
- Offset only opposing open balances of one person after explicit confirmation. Amount = min(outstanding receivable, outstanding payable). Allocate that amount separately on both sides. No cash or cashflow entry.
- For reconciliation compare actual and recorded raw balances at the same cutoff. Convert liability magnitudes to raw signs first. Post the absolute difference against dedicated adjustment equity. If equal, no posting. Recheck before committing. Never modify opening entries. See product scope for release gates.

## 5. Balance and aggregate formulas

All queries exclude `status = 'voided'` and apply the as-of cutoff.

### 5.1 Account balance

```
raw(account, asOf) =
  SUM(debit_minor) − SUM(credit_minor)
  over ledger_entries joined to non-voided transactions
  where occurred_at <= asOf and ledger_account_id = account.id
```

Display:

```
assetBalance       = raw
liabilityBalance   = −raw      // positive magnitude, UI renders -Rp
incomeBalance      = −raw      // positive means earned
expenseBalance     = raw       // positive means spent
```

### 5.2 User totals

```
userAssets      = Σ raw(asset, is_system = false)
userLiabilities = Σ −raw(liability, is_system = false)
accountsNet     = userAssets − userLiabilities
```

`accountsNet` may be negative. The UI shows it in the error color and clamps its balance-bar segment to zero width.

### 5.3 Receivables and payables

```
receivables = Σ raw(Accounts Receivable, asOf)     // asset, positive
payables    = Σ −raw(Accounts Payable, asOf)       // liability, positive magnitude
```

Each control account must reconcile to remaining principal for its direction. Include non-voided principals effective by the cutoff. Subtract only allocations whose transaction is effective by that instant and not voided. Current status cannot answer historical queries.

### 5.4 Net worth

```
netWorth = accountsNet + receivables − payables
```

This is the only net-worth formula. Do not use income minus expenses.

### 5.5 Cashflow

Income = credits minus debits on income accounts. Expenses = debits minus credits on expense accounts, including system fees exactly once. Net = income − expenses. Exclude transfer principal, lending, borrowing, repayments, offsets, opening balances and adjustments. Fees reduce net worth and cashflow by F.

### 5.6 Per-account monthly flows

For an asset account:

```
in  = Σ debits  in month
out = Σ credits in month
```

For a liability account:

```
in  = Σ debits  in month   // payments reduce the liability
out = Σ credits in month   // charges increase the liability
```

UI shows asset `in` green and `out` red; liability `in` green and `out` red with negative display for `out`.

### 5.7 Day net in transaction lists

For the visible filtered set:

```
dayNet = income
       + receivable settlements
       − expenses
       − payable settlements
```

Include the fee once in expenses when the transfer is visible. Exclude transfer principal, debt principal, offsets, adjustments, opening balances and voids. Zero is neutral; positive is green; negative is red.

### 5.8 Net-worth change

```
changePct = (netWorthEnd − netWorthPreviousEnd) / abs(netWorthPreviousEnd) × 100
```

If the previous value is zero, display `—` instead of a percentage. Format one decimal with a sign: `+2.4%`, `−1.2%`.

### 5.9 Dashboard as-of semantics

- Selected month = current month: as-of is now.
- Selected month = past month: as-of is the last instant of that month in the local timezone, converted to UTC.
- Net worth, accounts, receivables, and payables use the as-of instant.
- Cashflow and recent transactions are filtered to the selected month.
- Net-worth change compares the selected month end to the previous month end.

## 6. Debt lifecycle

### 6.1 Remaining balance

Remaining = original principal − sum of active allocations. Require 0 ≤ remaining ≤ principal. Zero is settled. A positive remainder is open, with a partial indicator when below principal. Due dates include the whole local day. Open items become overdue the next day. Undated items cannot be overdue. Keep opposite directions separate unless an offset posts.

### 6.2 Full and partial payments

1. In one database transaction load open items for one person and direction. Exclude principals later than the payment. Recheck against the preview. Reject stale submissions, overpayment, zero and empty groups.
2. Full uses all remaining eligible principal. Partial requires a positive amount below it. Order by opening instant ascending, then principal entry number for ties. This is oldest principal first, independent of due date.
3. Allocate min(item remaining, unallocated payment) to each eligible item until exhausted. Require the sum to equal the payment. Persist one balanced settlement and all allocations atomically. Do not redistribute existing payments.
4. Derive progress from active allocations divided by principal for the same item set. Count distinct people with outstanding amounts. Show each payment once in history even when it covers several items.

### 6.3 Reversal

Confirm the selected payment, account change and restored balance. Void its settlement and retain the entries and allocations. Exclude only those allocations from totals. Restore the exact amount previously applied per item. Preserve later payments. A second reversal must have no effect. Keep a reversal event in activity. Do not post an additional cash movement or send funds. Recheck both control accounts before commit.

### 6.4 Principal protection

Create the principal, entries and item together. While any active allocations exist prohibit principal accounting edits, voiding and counterparty changes. Reversing payment can reopen a settled item. Never silently remove offset allocations.

## 7. Editing and voiding

### 7.1 Metadata-only edits

These fields do not change the ledger:

- `title`
- `notes`
- receipt attachment

They update in place. `updated_at` changes; `entry_number` and `audit_ref` do not.

### 7.2 Accounting edits

These fields change the ledger:

- amount, method or transfer fee
- type
- account(s)
- category
- counterparty/direction (debt)
- occurred date/time
- due date (debt item metadata, but tied to the principal)

For an editable transaction, saving accounting changes:

1. Voids the original transaction (`status = voided`, `voided_at = now`).
2. Posts a new transaction with the new values and `replaces_transaction_id = original.id`.
3. Copies the receipt to the replacement.
4. For debt principal, voids the old debt item and creates a new one linked to the replacement.
5. For settlements, editing is not allowed; use §6.3.

The original remains in the database for audit. Reports use only the replacement.

### 7.3 Voiding rules

| Transaction | Void behavior |
|---|---|
| Expense / income / transfer | Set `status = voided`; exclude from reports |
| Debt principal, no active allocations | Void transaction and void debt item |
| Debt principal with active allocations | Not allowed; reverse applicable payments first |
| Debt settlement | Use §6.3 only |
| Opening balance | Immutable. Use reconciliation when enabled |
| Already voided | No-op |

Voiding does not delete ledger entries. It marks the transaction so all queries exclude it. Hard deletes are allowed only in development reset or tests.

### 7.4 Undo

After a delete, show a snackbar with Undo for 5 seconds. Undo restores the previous status (`cleared` or `reconciled`) and reopens any debt items voided in the same operation, provided no replacement transaction exists and no dependent settlement was created. If Undo is no longer possible, show a clear error instead of silently failing.

## 8. Validation rules

### 8.1 Common

- Amount > 0 and ≤ `99_999_999_999` whole rupiah.
- Title 1–80 characters after trimming.
- Notes ≤ 500 characters.
- Currency must be `IDR` in MVP.
- Transaction date/time must not be in the future (allow up to 1 minute of clock skew).
- Referenced accounts/categories must exist, be active, and not be archived.
- No two ledger entries in a transaction may use the same account with the same role.

### 8.2 By type

| Type | Rules |
|---|---|
| Expense | Category must be an expense category. Account must be an asset or liability user account. |
| Income | Category must be an income category. Account must be an asset user account. |
| Transfer | From and To must be different active user accounts. No category. |
| Debt lending | Counterparty required. Account must be an asset user account. Due date optional. Description required. |
| Debt borrowing | Counterparty required. Account must be an asset user account. Due date optional. Description required. |
| Settlement | Account must be an asset user account. At least one open item in the group. Use §6.2. |
| Opening balance | Amount may be zero? No: only create the transaction when amount > 0. Account must be new and user-facing. |

### 8.3 Uniqueness

- Active account names: unique case-insensitive within `(type)`.
- Active category names: unique case-insensitive within `(type)`.
- Active counterparty names: unique case-insensitive.
- `entry_number` and `audit_ref`: globally unique.
- One receipt per transaction.

## 9. Acceptance examples

| Case | Expected result in whole rupiah |
|---|---|
| BCA to GoPay 200000 with fee 1000 | Dr GoPay 200000, Dr admin expense 1000, Cr BCA 201000. Net worth and cashflow fall by 1000 |
| BI-FAST 200000 with example fee 2500 | Destination +200000, source −202500. Zero fee gives two legs and no expense |
| Hotel 260000 then dinner 60000 | Receipt 100000 leaves 160000 and 60000. Progress 31.25%. Receivables 640000 become 540000 |
| Receive remaining 220000 | Allocate 160000 and 60000. Ari owes 0. Total receivables 320000. Cashflow unchanged |
| Reverse first payment only | Reopen hotel for 100000. Keep dinner settled and later 220000 intact. Reversing before the second payment instead restores 320000 |
| Credit card expense 46900 | Dr category, Cr liability. Paying the card reduces asset and liability equally |
| Correct expense 46900 to 49900 | Original void, replacement linked. BCA falls by 3000 relative to prior display |
| Asset opening 2500000 | Dr asset, Cr opening equity. Income remains zero |
| Assets 30470000, liabilities 1250000, AR 640000, AP 5000000 | Accounts net 29220000. Net worth 24860000 |
| Offset 500000 vs 200000 | Dr AP 200000, Cr AR 200000. Receivable 300000 remains. Cash unchanged |
| Reconcile 28960000 to 28910000 | Dr adjustment equity 50000, Cr BCA 50000. Require reason. No expense |

## 10. Integrity gates

Validate currency, accounts, cardinality, roles, one positive side per entry and equal totals. Verify immutable history, unique references, replacement chains, allocations, direction, outstanding bounds, AR/AP equality and receipt ownership. Test historical cutoffs and failed writes. Never auto-repair balances. See [data checks](data-and-persistence.md).
