# NoMonai — Roadmap

> Status: V2 design contract · Last updated: 2027-01-01
>
> Build order, milestones, acceptance criteria, and risks. Each milestone should leave the app runnable and the test suite green.

## 1. Principles

- **Correctness before surface area.** The ledger engine and data layer ship before polished screens.
- **Vertical slices.** Each milestone produces a usable flow, not a layer of disconnected code.
- **Design system early.** Tokens and shared components exist before screen work to prevent drift.
- **Tests travel with features.** No milestone is done with failing tests or analyzer warnings.
- **No hidden scope.** Automation, OCR, cloud, and budgets stay out of MVP even if the mockups hint at them.

## 2. Build order

Prepare the Android SDK, a test device and local Git before M0. Start with the two installs and ledger engine, then build shared controls and a working account-to-expense flow before expanding the dashboard. Apply the [local verification gates](AGENTS.md#testing-and-quality-gates) at every milestone.

## 3. Milestones

### M0 — Project scaffold

**Goal:** A runnable Flutter app with the design system, shell, and empty routes.

**Deliverables:**
- `flutter create` with the Android target only, package name `nomonai`.
- `pubspec.yaml` with the packages in [`architecture.md`](./architecture.md).
- Lints, folder structure, `analysis_options.yaml`.
- `AppColors`, `AppTypography`, `AppSpacing`, `AppRadii`, `AppMotion`, `AppTheme`.
- Bundled Inter and Material Symbols.
- `go_router` with four tab placeholders, details placeholder, Add Transaction placeholder, Settings placeholder.
- `AppShell` with bottom nav and center FAB.
- Root `AGENTS.md` and `agents/` specs in place.
- README with run commands.

**Acceptance:**
- Both [Android flavors](architecture.md#17-android-environments) install side by side on an emulator with distinct labels and isolated data.
- Switch tabs and verify each branch preserves its placeholder state.
- Test [Android Back](design-system.md#shared-navigation) from each non-Home root, then Home. Verify an overlay or pushed placeholder handles Back before the shell.
- FAB opens the four quick actions.
- Verify the light theme under both system appearances.
- `flutter analyze` clean.

**Demo:** Navigate all tabs, open and close the modal.

---

### M1 — Data foundation and ledger engine

**Goal:** Every transaction recipe posts balanced entries and balances compute correctly.

**Deliverables:**
- Encrypted Drift schema v1, device key protection, system accounts and migrations.
- `Money`, `MoneyParser`, `MoneyFormatter`, `YearMonth`, `DateFormatter`.
- `LedgerService` with sealed drafts: expense, income, transfer with optional fee, debt lending/borrowing, partial and full settlement, reversal, opening balance.
- `voidTransaction` and `replace`.
- Repositories and DAOs for accounts, categories, transactions, debts, settings.
- `LedgerIntegrityChecker`.
- Debug `SeedService`.
- Unit tests for every recipe, formula, void/replace, debt status, money parsing.
- Repository tests with in-memory Drift plus encrypted file tests on Android.
- Verify encrypted first creation, restart, migration and rollback. Confirm an unkeyed reader cannot read the ledger. Test missing cipher, unavailable key and wrong key without data loss or plaintext fallback.

**Acceptance:**
- Posting each recipe yields debits = credits.
- Account balances, net worth, cashflow, and per-account flows match worked examples.
- AR/AP balances equal outstanding principal after allocations.
- Voiding and replacing preserve balances and audit links.
- Integrity checker passes on seed data and catches deliberate corruption.
- `flutter test` green.

**Demo:** A test-only script prints a seeded chart of accounts and balanced entries.

---

### M2 - Component gallery and shared UI

Build the [development gallery](architecture.md#165-component-gallery-and-golden-tests) with synthetic fixtures. Check component states against FigCraft, review representative goldens and verify the gallery is absent from prod.

### M3 - Account creation and transaction entry

Create an account, post its opening balance and record a first expense. Verify both balances after restart. Test the edit form here and its history entry point in M4.

Implement four quick actions, calculator, account and category pickers, calendar, receipts and change review. Reject fractional results until the user enters a whole amount. Exercise zero and positive fees. Verify atomic replacement and no Duplicate action. Block edits to allocated principal.

### M4 - Home, history and transaction details

Implement the empty first run, account creation path, month picker, balances, trends, activity and expanded plus menu. Verify month boundaries, trend inspection, masking and navigation with [Home](screens/dashboard.md).

Test search, filter combinations, date ranges, grouped totals and no matches. Inspect a fee-bearing transfer and its three ledger legs. Exercise receipt viewing, restricted actions, deletion and undo. Preserve list position and filters.

### M5 — Accounts

Verify local bank and wallet marks, fallback icons, opening balances, activity, privacy, editing, pinning, reordering, archiving and restoring. Check that archived history remains available and excluded accounts cannot be selected for new postings.

### M6 — Debts

Test both directions, people management, timeline ordering, due dates, payment progress and review. Pay across items, reverse the earlier payment and verify the later allocations remain intact. Reject stale reviews and overpayments. Reconcile remaining totals to AR and AP at each cutoff.

### M7 — Settings and data management

Test IDR and privacy preferences, parent and child categories, icons, pinning, ordering, archive and local CSV sharing. Verify fee rows, split payments and failed exports. Omit unavailable sections and permissions.

Verify optional native app lock, cancellation, protected app switcher snapshots and allowed foreground screenshots. Test portable encrypted backups and restoration with new device keys. Verify rollback on failure. In airplane mode test scheduled local archives, missed-run catch-up, loss of folder access, low storage and first-run restore. Confirm a failed job preserves the last valid archive.

### M8 — Polish, accessibility, and release candidate

**Goal:** Make the app trustworthy, fast, and shippable.

**Deliverables:**
- Every screen has loading, empty, and error states.
- Accessibility pass: semantics, 44px targets, text scale 1.3×, contrast.
- Performance pass: startup, list scroll, dashboard query, save.
- Golden tests for design-system components.
- Integration tests for the five core flows.
- Build and verify the signed personal APK. Test an in-place upgrade on Android with synthetic transactions, encrypted receipts and settings. Confirm balances and attachments survive without clearing storage.
- Final visual QA against [`design-system.md`](./design-system.md).
- Relevant specs updated to shipped behavior.

**Acceptance:**
- All release criteria in [`product-spec.md`](./product-spec.md) pass.
- `flutter analyze` clean, `flutter test` green, integration tests green.
- No raw hex, no dark-mode code, no new icon family.
- No crashes in a 30-minute manual test.
- CSV export and receipts work on Android.

**Demo:** End-to-end script: first run → add accounts → add transactions → lend → settle → export.

## 4. Later phases

Schedule separately after core acceptance. The design index includes these concepts for planning.

- iOS scaffolding, platform adapters, builds and device validation once access is available.
- Cloud backup integrations.
- Opt-in private local debt reminders.
- Manual reconciliation and same-person debt offsets with dedicated ledger tests.

No delivery order is implied. Reports, automation, OCR and integrations remain outside the release commitment.

## 5. Suggested first tasks (M0–M1)

1. `flutter create --platforms=android --org com.nomonai --project-name nomonai .`
2. Configure dev and prod flavors, packages and lints, then run `flutter pub get`.
3. Add fonts to `assets/fonts/` and declare them in `pubspec.yaml`.
4. Implement `AppColors`, `AppSpacing`, `AppRadii`, `AppTypography`, `AppTheme`.
5. Build `AppShell`, bottom nav, FAB, and placeholder routes.
6. Write table-driven tests before implementing `Money`.
7. Define Drift tables and generate code.
8. Start with a failing balance test for expenses, then implement `LedgerService.post`.
9. Add income and transfer recipes; test.
10. Add debt lending/borrowing and settlement; test.
11. Add `voidTransaction` and `replace`; test.
12. Add repositories and stream tests.
13. Add seed service and integrity checker.
14. Tag M1 when all tests are green.

## 6. Risks and mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Double-entry bugs | Wrong balances, lost trust | Pure ledger service, recipe tests, integrity checker |
| Scope creep from automation mockups | Delayed MVP | Feature flag off; post-MVP milestone |
| Visual drift from mockups | Inconsistent UI | Tokens, shared components, visual QA checklist, goldens |
| Date/timezone bugs | Wrong day/month grouping | Store UTC + local date; test month boundaries |
| Debt/ledger divergence | Wrong receivables | System AR/AP accounts; integrity check |
| Receipt storage leaks | Disk growth, privacy | Copy to sandbox, size limit, cleanup rules |
| SQLite migration errors | Data loss | Additive migrations, tests, no destructive SQL |
| Duplicate save taps | Duplicate transactions | Disable button, in-flight guard, atomic write |
| Large lists jank | Poor UX | Indexes, `ListView.builder`, pagination later |
| Font/icon bundling issues | Broken typography | Bundle assets, verify offline, license files |
| Android backup includes DB | Privacy surprise | Disable/exclude backup paths |

## 7. Release checklist

- [ ] Verify coverage gates and Android integration journeys. Check that dev and prod remain isolated, the signed APK upgrades in place and prod excludes seed data and the gallery.
- [ ] All core V2 flows implemented. Confirm deferred controls are hidden.
- [ ] Every transaction recipe tested and balanced.
- [ ] Integrity checker passes on seed and after edit/void/settle.
- [ ] Empty/loading/error states on every list.
- [ ] Accessibility pass at text scale 1.3×.
- [ ] Performance budgets met on a mid-range device.
- [ ] CSV export verified in Excel/Sheets.
- [ ] Receipts verified for JPEG/PNG/PDF.
- [ ] Android release manifest has no `INTERNET` permission.
- [ ] OS backups and transfers exclude live files. Test encrypted receipts and cross-device archive restore.
- [ ] Verify app lock on resume and app switcher privacy with lock on and off.
- [ ] The Android release build passes encrypted storage and key failure tests.
- [ ] No telemetry, no network calls, no remote fonts.
- [ ] Relevant specs updated.
- [ ] `flutter analyze` clean and `flutter test` green.
- [ ] Manual 30-minute end-to-end test passes.
