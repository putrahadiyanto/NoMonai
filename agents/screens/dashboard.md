# Dashboard and first launch

> V2 design contract · 2027-01-01

Route / · Home. References in [the index](../figcraft-index.md) include First launch / Dashboard, First account / BCA setup, V2 / Home and Quick actions.

Use the phone's local time for the heading on both empty and populated dashboards. Show “Good morning” before noon, “Good afternoon” from noon until 18:00 and “Good evening” from 18:00 until midnight. Refresh at each boundary and on resume. Keep the tab label “Home”.

## First run

Offer [Restore from backup](settings.md#backup-and-security) before account creation. Only open the local file picker on request. Cancellation returns to first run.

Seed system accounts only. Open the empty dashboard directly, without registration, network, permission prompts or an onboarding carousel. Show IDR, Rp0 totals, No change and an empty balance track. Add your first account opens the institution picker then the [account form](accounts.md). Show the nickname, institution and opening amount. Saving Rp2.500.000 produces the same net worth and zero income. An opening entry alone must not replace the first-transaction prompt. With no ordinary activity show No transactions this month and Add transaction.

## Populated Home

1. Show local greeting, month selector and Settings. Select month lists months newest first, current selection checked. No future months. Return updates every widget for the selected period.
2. Show net worth, change versus previous month end and a dated line of daily closing net worth. Use actual ledger history through the cutoff, including days without movement. Apply the [interactive trend behavior](../design-system.md#interactive-balance-trends) and provide an accessible summary. Use an em dash when previous worth is zero.
3. Cashflow presents net and labeled income and expenses. Relative bars divide by the larger nonnegative amount. Both zero means two empty tracks. Owed to me shows remaining receivables, initials and distinct people. Tap opens Debts filtered to receivables.
4. Show Accounts, Owed to me and I owe with proportional segments based on positive values. Keep signed labels even if a negative segment is clamped. Empty total gives an empty track. The worked example is Rp29.220.000 + Rp640.000 − Rp5.000.000 = Rp24.860.000.
5. Show up to ten recent transactions in the selected month, newest first, grouped by date. Open details on tap. Keep the [quick actions](../design-system.md#shared-navigation) above the safe area.

Current month ends at now. Past months use local month end. Never treat a partial payment as income. On failure keep the header and show “Could not load your dashboard.” with Retry. Verify first run, month changes, archived balances, negative worth, privacy and zero denominators.
