# NoMonai Specs

> Status: V2 design contract · Last updated: 2027-01-01
>
> This folder is the build contract for **NoMonai**, a local-first personal finance ledger built with Flutter. It is written for humans and AI coding agents.

## What NoMonai is

NoMonai is a mobile-first personal finance app that treats personal money like a real ledger:

- Every money movement is a balanced double-entry transaction.
- Accounts, receivables, and payables all roll up into one net-worth number.
- Data lives on the device. There is no sign-in, no cloud, and no network requirement.
- The UI reads like a well-kept bank statement: calm, dense, scannable, and explicit about accounting structure.

## Reading order

Read in this order before writing code:

| # | Document | Answers |
|---|---|---|
| 1 | [`product-spec.md`](./product-spec.md) | Who the app is for, what is in MVP, what is not |
| 2 | [`domain-model.md`](./domain-model.md) | Accounting rules, entities, transaction recipes, formulas |
| 3 | [`architecture.md`](./architecture.md) | Flutter stack, layers, routing, state, testing |
| 4 | [`design-system.md`](./design-system.md) | Tokens, typography, components, accessibility |
| 5 | [`data-and-persistence.md`](./data-and-persistence.md) | Drift schema, queries, CSV, receipts, migrations |
| 6 | [screen specifications](product-spec.md#6-first-release) | Screen-by-screen layout, data, interactions, states |
| 7 | [`roadmap.md`](./roadmap.md) | Build order, milestones, acceptance criteria |


Agent-specific working rules are in [`AGENTS.md`](./AGENTS.md). The repository root also has a short [`../AGENTS.md`](../AGENTS.md) pointer so agents discover this folder.

## V2 source of truth

Start with [working rules](AGENTS.md). Use the [product spec](product-spec.md) for release boundaries, the [domain model](domain-model.md) for amounts and invariants, and the [screen contracts](product-spec.md#6-first-release) for interactions. The [FigCraft index](figcraft-index.md) links the editable snapshot and identifies the visual examples by feature. The design system governs shared tokens. Earlier HTML and screenshots in design/ are read-only historical references.

## Glossary

| Term | Meaning |
|---|---|
| **Ledger** | The double-entry journal of all posted transactions |
| **Debit / Credit** | The two sides of every ledger entry; they must balance per transaction |
| **Asset** | Something owned: checking, savings, cash, e-wallet, receivables |
| **Liability** | Something owed: credit card, loan, payables |
| **Receivable** | Money a counterparty owes the user ("Owed to Me") |
| **Payable** | Money the user owes a counterparty ("I Owe") |
| **Counterparty** | A person or entity in a debt relationship |
| **Allocation** | Portion of a payment applied to a single debt item |
| **Posting** | Writing a balanced transaction to the ledger |
| **Void** | Excluding a transaction from reports while preserving its audit trail |
| **Reconciled** | Verified against an external statement. Manual reconciliation is post-MVP; seed/imported data can be reconciled |
| **Net worth** | Net accounts + open receivables − open payables |
| **Cashflow** | Income minus expenses for a period. Transfer fees count as expenses. Principal and repayments are excluded |
| **Entry number** | Human-readable sequential transaction number shown as `DBL-ENTRY #8402` |
| **Audit ref** | Human-readable transaction reference such as `tx_20261012_081422` |

## Status

- **Specs:** Core V2 release contract.
- **Implementation:** Android M0 shell and placeholder routes are present.
- **Next step:** Verify M0 on Android and implement the [M1 ledger and storage milestones](roadmap.md).
- **Legacy design folder:** treat as read-only when present. Use the bundled FigCraft snapshot for V2.

## Maintaining these specs

- Change the spec before changing behavior. If implementation reveals a better rule, update the relevant doc in the same change.
- Keep the screen specs and [`design-system.md`](./design-system.md) aligned with the reference screens.
- Record each decision and its rationale in the spec that owns the topic. Link to it from other specs instead of duplicating it here.
- Update the "Last updated" line in the affected doc.
- Keep money, date, and ID rules identical across all documents.
