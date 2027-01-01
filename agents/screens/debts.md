# Debts and people

> V2 design contract · 2027-01-01

Route /debts. Use the [timeline, full payment, partial payment and reversal frames](../figcraft-index.md). See the [domain model](../domain-model.md) for posting and allocation rules.

## Overview

Show Owed to me and I owe side by side. Underline the selected tab among All, Owed to me, I owe and Settled. A highlighted overdue item gives name, description, amount, direction, days overdue and View details. Upcoming is a dated timeline with initials and explicit direction. Show undated open items without inventing a due date. Preserve partially paid status alongside overdue information. The settled view is historical. Never add settled principal to current outstanding totals.

People opens local search, add and edit. Require a unique trimmed name of 1–60 characters. Optional phone and notes are local only. Derive initials. The profile separates both directions and links to their items. No invitations or address-book upload. Empty directions show “No one owes you” or “You owe no one” and Add debt with that direction preselected.

## Record payment

1. Details shows outstanding amount, person, due status, original items, remaining per item, progress and chronological history. Record payment opens Full payment or Partial payment. Display whether money is received or paid.
2. Full uses the latest outstanding total. Partial uses the [calculator](add-transaction.md), amount, remaining and oldest-first item allocation preview. Both require a valid asset and date. Optional note. No future payments. Never allocate across people or directions.
3. Confirm once through LedgerService. Preserve the form on invalid, stale, failed or excessive payments. Show amount, receiving or paying account, date, applied items and still owed. Return to updated details and overview. The final shared screen says Total received when showing cumulative receipts, distinct from the last installment.
4. For Ari, Rp260.000 hotel then Rp60.000 dinner yields Rp320.000. Receiving Rp100.000 leaves Rp160.000 and Rp60.000, 31.25% paid. Overall Owed to me changes from Rp640.000 to Rp540.000. Final Rp220.000 leaves Ari at zero and total Rp320.000.
5. A payment row opens details. Confirm Reverse payment with account impact, restored items and total. Keep the original and reversal in history, exclude only the selected payment from live allocations and prevent a second reversal. Reversing the first installment before the second restores Rp320.000 and reduces BCA by Rp100.000.

## Later concepts

- Mutual balances may be offset only after the user confirms an agreement with the same person. Preview both items and zero account movement. Rp500.000 versus Rp200.000 leaves Rp300.000 receivable. Never net automatically.
- Debt reminders use local device scheduling with opt-in permission. Locked preview hides names and amounts. Unlocked examples show an upcoming payable or overdue receivable. View opens the relevant record. Record payment opens review only. Recheck the live balance and cancel obsolete reminders after settlement, correction or reversal. The sample dates are not a scheduling policy.
