# Transactions and search

> V2 design contract · 2027-01-01

Route /transactions · Transactions. See [History & search](../figcraft-index.md). Preserve tab scroll, query and active filters across navigation.

- Header opens search. Use filter pills All, Expenses, Income, Transfers, Debts. The empty All state says “No transactions yet” and offers Add transaction. An empty type offers its corresponding form.
- Group by stored local day descending. Within a group order by occurrence and entry number descending. Show the filtered day net from [§5](../domain-model.md). A group card contains icon, description, category and account or transfer route, amount and local time. A transfer stays neutral. Include its fee in day net once.
- Tap opens [Transaction Details](transaction-details.md). Long press exposes Edit transaction only when eligible. Include an accessible alternative via Details. No Duplicate action. The corrected original stays in audit history.
- Search locally with a 250 ms debounce. Match description, notes, account, category and counterparty case-insensitively. Combine with the active tab, inclusive local date range, account, category, type and inclusive minimum/maximum positive header amount. Match both sides of a transfer. Validate ordered ranges before applying.
- Filters opens a sheet. Date presets are This month, Last month and Custom. Use Monday-first selection with highlighted endpoints. Apply dates returns to the sheet. Show the result count before applying. Display applied filters as removable chips. Reset filters clears the draft. Clear all removes filters. Cancel returns to the list and exits search.
- No matching transactions preserves the query and offers Clear filters. Failed reads offer Retry. Delete returns a five-second Undo snackbar. Test a many-item settlement appears once, filtered totals cover the full result set, replacing a record removes its original, and reset restores the list.
