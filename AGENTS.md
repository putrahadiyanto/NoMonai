# NoMonai — Agent Entry Point

NoMonai is a local-first personal finance ledger built with Flutter. The full specification set lives in [`agents/`](./agents/).

## Read first

1. [`agents/README.md`](./agents/README.md) — index, reading order, glossary
2. [`agents/AGENTS.md`](./agents/AGENTS.md) — working rules and quality gates
3. [`agents/product-spec.md`](./agents/product-spec.md) — scope and personas
4. [`agents/domain-model.md`](./agents/domain-model.md) — double-entry rules and formulas

Then read the architecture, design system, data spec, and the relevant screen spec.

## Non-negotiables

- Money is integer minor units (whole IDR, scale 0), never `double`.
- Every transaction must balance. All ledger writes go through `LedgerService`.
- Ledger entries are immutable; corrections void and replace.
- Local-first: no network, no telemetry, no remote fonts in MVP.
- Light mode only. One token set. No gradients, emojis, illustrations, or new hues.
- Use [the V2 frame index](agents/figcraft-index.md) for visuals. `design/` is read-only reference material.
- Run `flutter analyze` and `flutter test` before declaring work done.

If the specs do not cover a case, stop and ask rather than inventing behavior.
