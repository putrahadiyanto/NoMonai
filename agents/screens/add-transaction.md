# Add and edit transaction

> V2 design contract · 2027-01-01

Root modal /add-transaction. See the [frame index](../figcraft-index.md) for entry, picker, calculator, date, validation and edit variants. Quick actions preselect the type. Show Cancel, one title and one bottom action. Keep Save above the safe area or keyboard.

## Form

| Type | Fields | Effect preview |
|---|---|---|
| Expense | Asset or liability, expense category | Spending from selected account |
| Income | Asset, income category | Receipt into selected account |
| Transfer | Distinct active From and To, method, optional Biaya admin | Destination gets principal. Show total leaving source and fee separately |
| Debt | Owed to Me / I Owe, person, asset, optional due date | Paid from for lending, Received in for borrowing. Explain exclusion from spending or income |

Every type requires a positive IDR amount, trimmed 1–80 character description and local date/time. Notes up to 500 characters and one receipt are optional. Preserve common values on type change and reset incompatible fields. Default date/time to now. Reject future occurrences beyond the domain clock-skew allowance. Due dates may be future or absent.

### Calculator and fees

Use the four-column keypad on expense, income, edit and partial payment. Reuse amount entry for transfer and debt. Rows are 7 8 9 ÷, 4 5 6 ×, 1 2 3 −, 000 0 backspace +. Hold backspace to clear. Show the expression and live result. Tap the result to apply it. Persist the confirmed amount only. Group IDR digits with dots. Never interpret a separator as a fractional rupiah.

Evaluate using exact integer operations and checked intermediates. Division by zero, incomplete expressions, overflow and nonpositive transaction amounts block Save. For Rp10.000 ÷ 3 show Rp3.333 and a remainder of Rp1. Require explicit whole-rupiah entry before commit. Do not round, truncate on save or silently assign the remainder. Test Rp125.000 + Rp35.000 = Rp160.000 and Rp0 validation.

Biaya admin opens a fee sheet. Support No fee and a nonnegative whole-rupiah fee. Top-up Rp1.000 and BI-FAST Rp2.500 are examples, never bank rate guarantees. For Rp200.000 sent to GoPay, show Rp201.000 leaving BCA with the Rp1.000 fee, or Rp200.000 without it. Never post the fee twice. Recalculate on edits. See [transfer recipe](../domain-model.md).

## Pickers

- Select account searches eligible active assets and liabilities. Show institution mark, nickname, masked suffix and balance. Check the selected row. Exclude the other transfer side. Add account returns to this draft.
- Select category filters by type and search. Use a checked icon grid, pinned options and two-level names. Add category returns the saved choice. Do not offer user categories on transfer or debt.
- Select counterparty searches people and offers Add person. Select the newly created person. Keep a person's two debt directions separate.
- Date and time uses Monday-first calendar, Today and Yesterday shortcuts, then the hour, minute and AM/PM wheel. Apply commits the draft date. Cancel preserves the previous value.
- Receipt offers Camera, Gallery or Files on demand. Accept JPEG, PNG, HEIC or PDF up to 10 MB. Preserve Files when camera access is denied. Encrypt each imported file in private storage. Show progress, attachment and removal. Clean up temporary copies on failure or discard.

## Save, review and recovery

Validate on blur and submit. Explain missing account, category, person or description at the field. Reject an identical transfer pair. Keep draft values on errors, enable Retry, and prevent duplicate submissions. Invalid zero shows “Enter an amount greater than Rp0.” A dirty Cancel or Back asks Discard changes? with Keep editing and Discard.

Edit Transaction prefills all fields. Highlight changes. Review changes shows original and new amount, account and projected balance difference, including both sides and fee for transfers. Verify the Rp46.900 → Rp49.900 correction reduces BCA by Rp3.000. Save changes performs the atomic [correction](../domain-model.md) and returns to the corrected record. Metadata-only changes preserve financial entries. No duplication. New saves close only after LedgerService succeeds and update all dependent screens.
