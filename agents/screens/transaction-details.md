# Transaction Details

> V2 design contract · 2027-01-01

Root route /transactions/:id. Use the V2 receipt layout and [ledger-open state](../figcraft-index.md). Back returns to the originating list or account. Keep delete separated from the bottom Edit transaction action.

## Read order

1. Category icon, account movement or initials, description, signed or neutral IDR amount, date and time. Principal of a transfer or debt stays neutral.
2. Group labels and values. Expense and income show Category, Account with local logo and masked suffix, and Notes. Transfers show From, To, method and Notes. Debt shows person, direction, due date, Paid from or Received in, and Notes. Use a dash for absent values.
3. Show View receipt only when attached. Include file name and size. Authenticate and decrypt the attachment for in-app viewing. On integrity failure show an error without opening it. Missing files show “Receipt file not found.” No OCR verification claims.
4. Show status and entry number in Ledger impact. Allow expansion and collapse without losing position. Show all debit legs first then credits, with account and role. Debit and credit indicators here describe journal sides, distinct from cashflow signs. Never present an imbalance as cleared.
5. Include human-readable audit reference. Show the replacement relationship for corrections. No raw IDs. A voided record is read-only in history.

## Transfer and debt details

Show recipient amount, Biaya admin as an expense, and total from source. Example: GoPay receives Rp200.000, fee Rp1.000, BCA debited Rp201.000. Zero fee may display Rp0 but creates no zero-value posting. Show BI-FAST and top-up using the same principal/fee rules.

For informal loans show the asset and corresponding AR or AP entry. From payment history show the actual amount, asset, applied items and remaining balance. Use the dedicated [reversal](debts.md) path.

## Actions

Expense, income, transfer and unallocated debt principal allow [Edit](add-transaction.md) and Delete. Hide both on opening balances, allocated principals, settlements, adjustments, offsets and voided entries. Explain restrictions. Never expose Duplicate. Confirm “Delete transaction?” with “This voids the entry and removes it from reports. The audit trail is kept.” Cancel leaves everything unchanged. On success return to the list and show Transaction deleted with Undo for five seconds. A dependency or replacement blocks an invalid undo.

Test read failure, unavailable ID, missing receipt, edited/voided history, protected records, split fees and repeated expansion.
