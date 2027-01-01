# Accounts

> V2 design contract · 2027-01-01

Route /accounts. Follow [Accounts and Organization](../figcraft-index.md). Keep the summary distinct from the Debts timeline.

## Overview and privacy

Show net account balance, assets and liabilities, a proportional distribution bar and an eye control. Exclude AR/AP from these user totals. Use positive magnitudes for segment lengths, clamp negative contributions to zero and leave the track empty at zero. Mask summary and row amounts together. The Settings preference supplies the initial privacy state. Avoid exposing concealed figures to assistive technology.

Group compact rows by Bank accounts, Digital wallets, Cash and Credit cards & loans. Use institution mark, nickname, optional last four, signed balance and chevron. Liabilities show the amount owed with a minus sign. Archived accounts stay in ledger totals and history, outside active lists and pickers. If no accounts exist, show No accounts yet with Add account. Handle loading, Retry and empty groups.

## Add and manage

1. Add opens a searchable Indonesian institution grid. Banks include BCA, Mandiri, BRI, BNI, BSI, CIMB Niaga, Bank Jago, SeaBank, blu, Jenius and GoPay Tabungan. Wallets include GoPay, OVO, DANA, ShopeePay, LinkAja and i.saku. Other account supports cash and generic institutions. Logos identify local records only. Never request bank credentials.
2. Collect name or nickname (trimmed 1–40), type, icon and nonnegative opening amount. Support bank, wallet, physical cash, other asset, credit card, loan and other liability. Name uniqueness follows the domain rules. Keep optional suffixes to four digits. For zero create no journal entry. Otherwise create account and opening posting atomically.
3. Details shows institution, masked identifier, [interactive closing balance trend](../design-system.md#interactive-balance-trends), monthly in/out, Income, Expense, Transfer and up to five recent entries. Prefill eligible actions. Open transaction details from activity. Empty history remains navigable.
4. More opens Edit, Pin, Reorder and Archive. Reorder within groups and keep pinned items first. Management includes archived accounts with Restore. Edit name and mark. Lock type once entries exist. Opening balances are read-only. Confirm archive, explain that history and balance remain, and revalidate name uniqueness on restore.

## Later concept · Reconciliation

From Edit account compare a manually supplied balance against the ledger at the same date. Offer Find a transaction, cancel or Review adjustment. Require a reason and before/difference/after preview. Confirm a balanced equity adjustment only if the amount still differs. Preserve the earlier balance, reason and audit trail. Never rewrite history or classify the adjustment as cashflow. See [worked example](../domain-model.md). No bank connection.
