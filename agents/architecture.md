# NoMonai — Architecture

> Status: V2 design contract · Last updated: 2027-01-01
>
> Source of truth for the Flutter implementation: stack, layers, routing, state, data flow, testing, and platform constraints.

## 1. Goals and constraints

The architecture optimizes for:

1. **Correctness.** The ledger is the product. Accounting logic must be testable and isolated.
2. **Local-first.** No network, no backend, no account system in MVP.
3. **Small surface.** A solo-developer-friendly app, not an enterprise platform.
4. **Reactive UI.** A write updates every affected screen without manual refresh.
5. **Testability.** Ledger rules and screens can be tested without a device.
6. **Design fidelity.** Tokens and components map directly to the reference screens.

Non-goals for MVP: cloud sync, multi-user, offline conflict resolution, cloud backup, push notifications, web/desktop release.

## 2. Stack

Build the Android client with Flutter and Dart. Riverpod provides state and dependency injection for feature-first MVVM. Keep the ledger in pure Dart for independent testing. Use GoRouter and [Drift with encrypted SQLite](data-and-persistence.md#encrypted-open-and-recovery).

The [Flutter UI foundation](design-system.md#flutter-foundation) and its asset and formatting packages are confirmed. The SQLite3MultipleCiphers build hook is configured. Runtime key handling and Android device checks are pending. See section 16 for testing.

| Concern | Choice | Why |
|---|---|---|
| Framework | Flutter (stable channel), Dart 3.x | Single codebase, strong mobile UI, good local data ecosystem |
| State | Riverpod (`flutter_riverpod`) | Testable, composable, no BuildContext coupling |
| Routing | `go_router` | Declarative routes, shell routes, deep-link ready |
| Database | Drift + encrypted SQLite | Typed SQL, reactive streams, migrations, transactions |
| Money | Custom `Money` value object | Integer whole rupiah, no floating point |
| Formatting | `intl` | Currency, dates, pluralization |
| Local time | `clock` | Time-based greetings and deterministic date tests |
| IDs | `uuid` | UUID v7 preferred, v4 fallback |
| UI | Flutter Material controls with NoMonai theme and components | Native layout, animation, haptics and CustomPainter charts |
| Institution artwork | `flutter_svg` and Flutter image assets | Bundled SVG, PNG and WebP |
| Icons | `material_symbols_icons` | Material Symbols Outlined, bundled |
| Fonts | Bundled Inter 400/600 | Offline, no runtime font fetch |
| Files | `file_picker`, `image_picker`, `path_provider`, `path` | Receipt attach and local storage |
| Receipt viewer | In-app preview | Keep decrypted files private |
| Share/export | `share_plus`, `csv` | CSV export through the system share sheet |
| App metadata | `package_info_plus` | Version display |
| Collections | `collection` | Equality, grouping helpers |
| Tests | `flutter_test`, `integration_test`, `mocktail`, `fake_async` | Flutter tests, selective mocks and controlled timers |
| Codegen | `drift_dev`, `build_runner` | Drift only |
| Lints | `flutter_lints`, `custom_lint`, `riverpod_lint` | Catch provider mistakes early |

Pin exact versions in `pubspec.yaml` at project initialization. Do not add packages without updating this table.

### 2.1 Explicitly not used in MVP

- `google_fonts` (runtime font fetch; bundle fonts instead)
- Firebase, Sentry, analytics, ads, crash reporting
- `http`/`dio` for app data
- Freezed / json_serializable (Drift generates data classes; use Dart 3 sealed classes for drafts)
- Riverpod code generation (manual providers are enough; fewer build steps)

## 3. Project structure

Organize by feature. Add folders only when they have a responsibility.

```text
lib/
  main.dart
  app/                 bootstrap, provider wiring, router, shell, theme
  core/
    money/             integer IDR and exact arithmetic
    ledger/            LedgerService, posting rules, drafts, storage contracts
    database/          local store, transaction adapter, migrations
    errors/
    formatting/
  shared/              components, pickers, sheets, animations
  features/
    dashboard/
    transactions/      list, details, add and edit
    accounts/
    debts/
      presentation/    screens and feature widgets
      application/     Riverpod view models and providers
      domain/          feature-specific values and rules
      data/            repository implementations
    settings/
```

Use the same layout where needed in each feature. Keep shared financial types and allocation rules in core/ledger so the engine never imports a feature. Share data through contracts. Never import another feature's presentation code. Extract a use case only when coordination is complex or reused.

## 4. Layers and dependency rule

- **View** renders state, owns transient focus and animation, and forwards user actions.
- **View model** uses Riverpod to expose immutable state, coordinate reads and submit commands. It maps errors to UI state. It never holds a BuildContext.
- **Domain** owns financial invariants and defines the interfaces required for atomic writes. Use pure Dart with no Flutter, Riverpod, database or file plugin imports.
- **Data** implements repository and transaction interfaces, maps storage rows to domain values and publishes committed changes. Keep concrete adapters in the app wiring and data layer.

Views depend on view models. View models consume the domain and repository contracts. Data implementations depend on those contracts. Wire concrete dependencies at the app root using Riverpod.

For a partial payment, the view model requests a domain preview. On confirmation LedgerService runs validation, allocation and posting inside one storage transaction supplied by the adapter. Reject stale previews. Only committed data updates the Home, Debts, Accounts and Transactions streams. Never calculate a second balance in the UI.

Test the domain with pure Dart fakes, view models with provider overrides and storage adapters with rollback and query tests.

## 5. Bootstrap and dependency injection

`main.dart` is intentionally thin:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openEncryptedDatabase();
  await bootstrap(database);
  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: const NoMonaiApp(),
    ),
  );
}
```

`bootstrap.dart`:

1. Configure `SystemChrome` (portrait, dark icons on the light status bar).
2. Run migrations only after the [encrypted open checks](data-and-persistence.md#encrypted-open-and-recovery) pass. Route failed opens to a blocking recovery state before starting the ledger UI.
3. Seed system accounts if missing.
4. Only in a debug dev build with explicit seed opt-in and an empty database, seed demo data.
5. Run the integrity checker in debug and log issues.
6. Install a guarded error handler that logs in debug only.

Example app wiring with the proposed database adapter:

```dart
final appDatabaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());

final ledgerServiceProvider = Provider<LedgerService>((ref) {
  return DefaultLedgerService(DriftLedgerStore(ref.watch(appDatabaseProvider)));
});

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return DriftAccountRepository(ref.watch(appDatabaseProvider));
});
```

No service locator, no global mutable singletons, no `BuildContext` in repositories.

## 6. State management

### 6.1 Provider types

| Need | Provider |
|---|---|
| Static dependency | `Provider` |
| Reactive list/detail read | `StreamProvider` / `StreamProvider.family` |
| One-shot action with state | `AsyncNotifierProvider` |
| Ephemeral form state | `AutoDisposeNotifierProvider` or local `StatefulWidget` state |
| Derived aggregate | `Provider` watching streams |

Use manual providers. No `riverpod_generator` in MVP.

### 6.2 Families

- Key list providers by value objects with correct `==`/`hashCode`: `TransactionsFilter`, `YearMonth`, `DebtDirection`.
- Do not use raw `DateTime` as a family key; use `YearMonth`.
- Use `autoDispose` for screen-scoped providers (details, forms, filters) so memory does not grow.

### 6.3 View models

- `AddTransactionViewModel` owns form state, validation, and save.
- `SettleDebtViewModel` owns the settle sheet state.
- `SearchViewModel` owns the query and a 250ms debounce timer.
- View models expose immutable state and intent methods. They do not hold `BuildContext`.
- Save actions set `isSubmitting`, disable the button, and prevent double submission.

### 6.4 Reactivity

```
write → LedgerService (DB transaction) → Drift stream invalidation → repository stream
      → StreamProvider → screen rebuild
```

Never manually refresh lists after a write. If a screen does not update, fix the query or stream, not the widget.

## 7. Routing

Use `go_router` with a root navigator and `StatefulShellRoute.indexedStack`. Each tab keeps its own navigation stack so users can check an account and return to a filtered transaction list. Define routes manually for the first release.

| Route | Screen | Shell | Transition |
|---|---|---|---|
| `/` | Dashboard | Tab 0 | None |
| `/transactions` | Transactions | Tab 1 | None |
| `/accounts` | Accounts | Tab 2 | None |
| `/debts` | Debts | Tab 3 | None |
| `/transactions/:id` | Transaction Details | Root push | Platform slide |
| `/add-transaction` | Add Transaction | Root modal | Slide up |
| `/add-transaction?edit=<id>` | Edit Transaction | Root modal | Slide up |
| `/add-transaction?type=debt&direction=receivable` | Add Debt | Root modal | Slide up |
| `/settings` | Settings | Root push | Platform slide |
| `/settings/categories` | Categories & Tags | Root push | Platform slide |
| `/accounts/manage` | Accounts Management | Root push | Platform slide |
| `/settings/privacy` | Privacy Policy | Root push | Platform slide |
| `/accounts/add` | Institution and account form | Root push | Platform slide |
| `/accounts/:id` | Account activity and edit | Root push | Platform slide |
| `/debts/people` | Manage people | Root push | Platform slide |
| `/debts/:id` | Person activity by direction | Root push | Platform slide |
| `/debts/:id/payment` | Amount, allocations and review | Root modal | Slide up |

Keep date, month, range, calculator, picker and reversal dialogs in caller state. Supply the selected settlement ID for reversal. Pass type and direction as validated parameters. Preserve filters across overlays.

Implementation notes:

- Switch tabs with `goBranch`. Keep tab scroll state mounted and scope search, date and filter providers to their branch. The center plus is an overlay, never a branch.
- The bottom navigation and FAB live in `AppShell` and are hidden for root-pushed routes.
- The center FAB opens the four quick actions. Push the chosen type into the form.
- The Debts app-bar person_add opens `/add-transaction?type=debt&direction=<active>`.
- Transaction Details Edit opens `/add-transaction?edit=<id>`.
- Use `parentNavigatorKey: rootNavigatorKey` for pushed/modal routes so they cover the shell.
- Parse query parameters defensively; invalid IDs show a not-found state, not a crash.
- Apply [Android Back priority](design-system.md#shared-navigation) at the shell only after overlays and child routes have handled Back. Select Home with `goBranch(0)` without pushing a duplicate Home route. Allow normal system Back at the Home root.
- Do not use named `Navigator.push` for these routes.

### 7.1 App shell

- 4 tab roots plus center FAB.
- Bottom nav labels: Home, Transactions, Accounts, Debts.
- FAB is always visible on tab roots.
- Active tab uses `primary` `#123B2C` and semibold label; inactive uses `onSurfaceVariant`.
- No dot indicator; color and weight are enough.
- Shell content is wrapped in `SafeArea` and constrained to max width 480 on large screens.

## 8. Ledger service API

All writes that affect the ledger go through `LedgerService`. It determines the atomic write boundary through a domain storage interface. The adapter opens, commits or rolls back the database transaction.

```dart
sealed class TransactionDraft {
  final DateTime occurredAt;
  final String title;
  final String? notes;
  final int amountMinor;
  final String currency;
  final String? receiptTempPath;
}

final class ExpenseDraft extends TransactionDraft {
  final String accountId;
  final String categoryId;
}

final class IncomeDraft extends TransactionDraft {
  final String accountId;
  final String categoryId;
}

final class TransferDraft extends TransactionDraft {
  final String fromAccountId;
  final String toAccountId;
  final int feeMinor;
  final String? transferMethod;
}

final class DebtLendingDraft extends TransactionDraft {
  final String counterpartyId;
  final String accountId;
  final DateTime? dueDate;
}

final class DebtBorrowingDraft extends TransactionDraft {
  final String counterpartyId;
  final String accountId;
  final DateTime? dueDate;
}

final class SettlementDraft extends TransactionDraft {
  final String counterpartyId;
  final DebtDirection direction;
  final String accountId;
  final List<String> debtItemIds; // reviewed snapshot, revalidate under lock
  final Map<String, int> reviewedAllocations;
}

final class OpeningBalanceDraft extends TransactionDraft {
  final String accountId;
  final bool isLiability;
}

final class PostedTransaction {
  final String id;
  final int entryNumber;
  final String auditRef;
}

abstract interface class LedgerService {
  Future<PostedTransaction> post(TransactionDraft draft);
  Future<void> reverseSettlement(String transactionId);
  Future<void> undoVoid(String transactionId);
  Future<void> voidTransaction(String transactionId);
  Future<PostedTransaction> replace(String transactionId, TransactionDraft draft);
}
```

`post` MUST:

1. Validate the draft (domain rules, active references, amount).
2. Open a database transaction.
3. Generate the transaction ID, entry number, and audit ref.
4. Insert the transaction.
5. Insert the balanced recipe, including a third entry for a positive transfer fee.
6. Recompute oldest-first allocations under lock, reject stale reviews and persist allocations and item states together.
7. Finalize the encrypted attachment if provided. Clean up staged files on rollback.
8. Commit.
9. Return `PostedTransaction`.

Any failure rolls back all writes. Never insert the transaction first and "fix" entries later.

`replace` follows the edit rules in [`domain-model.md`](./domain-model.md): void the original, post the replacement, copy the receipt, and link `replaces_transaction_id`.

`voidTransaction` follows the void rules: mark voided, retain entries and reject allocated principals and settlements. Only reverseSettlement may reverse payments. Recompute affected items from remaining active allocations. Restrict undoVoid to eligible ordinary deletes.

## 9. Repositories and queries

Repositories are read models plus thin write coordination:

| Repository | Reads | Writes |
|---|---|---|
| `AccountRepository` | `watchAccountsOverview(YearMonth)`, `watchAccount(id)`, `watchAccountTransactions(id)` | create/update/archive account (delegates opening balance to `LedgerService`) |
| `CategoryRepository` | `watchCategories(type)`, `watchCategoryUsage(id)` | create/update/archive category |
| `TransactionRepository` | `watchTransactions(filter)`, `watchDetail(id)`, `watchDashboard(month)` | delegates writes to `LedgerService`; void/undo |
| `DebtRepository` | `watchDebts(direction)`, `watchDebtGroup(counterpartyId, direction)` | add debt/settle via `LedgerService` |
| `SettingsRepository` | `watchSettings()` | balance visibility and read-only IDR |

Query rules:

- Aggregate in SQL, not in Dart, for dashboard totals and account balances.
- Index `transactions(occurred_at)`, `transactions(occurred_local_date)`, `ledger_entries(ledger_account_id)`, `ledger_entries(transaction_id)`, `debt_items(direction, status, due_date)`.
- Exclude voided transactions in every query.
- Use `occurred_local_date` for day/month grouping; use UTC instants for as-of cutoffs.
- Never load all ledger entries to compute a total.
- Streams should emit after a write without a manual refresh.

## 10. Error handling

Domain exceptions in `core/errors/app_exception.dart`:

```dart
sealed class AppException implements Exception {
  final String message;
}

final class ValidationException extends AppException {
  final String? field;
}

final class LedgerImbalanceException extends AppException {}
final class NotFoundException extends AppException {}
final class ConflictException extends AppException {}
final class StorageException extends AppException {}
```

Rules:

- Validate early in view models for inline field errors.
- The ledger service re-validates and throws `ValidationException` or `LedgerImbalanceException`.
- View models catch domain exceptions and map them to form errors or snackbars.
- Screens show `ErrorState` for failed streams; actions show a snackbar for failed writes.
- Never swallow errors with empty `catch` blocks.
- In release, do not log amounts, notes, counterparties, or receipt paths.
- Unknown errors show a generic message: "Something went wrong. Try again."

## 11. Formatting and shared utilities

| Utility | Responsibility |
|---|---|
| `Money` | Value object, integer whole rupiah, arithmetic, comparison |
| `MoneyParser` | Parse user input into `Money`; reject invalid/negative/zero |
| `MoneyFormatter` | `Rp1.234.567`, signed variants, compact? No compact in MVP |
| `DateFormatter` | Today/Yesterday/`Oct 24`, `12 Oct 2026`, `10:45 AM` |
| `YearMonth` | Value object for month keys, previous/next, start/end instants |
| `Pluralizer` | `1 item` / `2 items`, `1 account` / `3 accounts` |
| `AppStrings` | Centralized English copy; future l10n seam |

- Format integer IDR with dot grouping and no decimals, e.g. Rp12.400. Use integer quotient and remainder for division.
- Dates use `intl` `MMM d`, `d MMM yyyy`, `h:mm a`.
- Uppercase micro labels are applied by the component, not baked into the string.
- All monetary `Text` widgets use `MoneyText` or a style with tabular figures.

## 12. Feature flags

```dart
abstract final class AppFeatures {
  static const reconciliation = false, offsets = false, reminders = false;
  static const backupRestore = true, systemAppLock = true;
  static const automation = false;
  static const ocr = false;
  static const csvExport = true;
  static const receipts = true;
  static const debugSeed = bool.fromEnvironment('NOMONAI_SEED');
}
```

- Flags are compile-time constants in MVP. Do not build a remote flag system.
- When `automation` is false, hide the Settings automation section entirely.
- When `ocr` is false, receipt metadata shows "Attached", not "Verified OCR".
- When `debugSeed` is false, never seed demo data.

## 13. Platform and responsiveness

- Target Android 8.0 (API 26)+ only for launch. Keep platform services behind adapters so later iOS support can reuse the ledger and UI.
- Portrait only in MVP. Lock orientation on phones.
- Content max width 480px, centered on tablets and large screens. Background fills the rest.
- Use `SafeArea` for top/bottom; bottom nav includes the bottom inset.
- Status bar: light background, dark icons. Navigation bar: background color, dark icons.
- No web/desktop release. Running on Windows for development is allowed but not a target.
- Android release manifest should not request `INTERNET`. Debug manifests may include it for Flutter tooling.
- Disable Android auto-backup or exclude the database and receipts via backup rules.

Use a local scheduler for [automatic archives](data-and-persistence.md#automatic-local-backups). Background execution is best effort. Recheck overdue work when the app opens. Never require network access, a provider login or unattended authentication prompts.

## 14. Security and privacy

- No network calls in app code. No `http`, `dio`, or analytics.
- No telemetry. Crash logs stay on-device in debug.
- Receipts and the database live in the app sandbox.
- Do not log financial values or personal names in release.
- CSV export is explicit and user-initiated through the share sheet.
- Require [encrypted storage and portable archives](data-and-persistence.md) from launch. Offer optional native authentication. Store lock policy locally per device, outside restored settings. Gate all entry paths while locked, including resume and receipt previews.
- Conceal the entire window before the OS captures a recent-apps snapshot, even when app lock is off. Restore content only when active and authorized. Keep ordinary foreground screenshots enabled.
- The local-first note in Settings must be accurate: on-device storage, no remote cloud reliance.

## 15. Performance budgets

| Scenario | Budget |
|---|---|
| Cold start to first frame | < 2s on mid-range Android |
| Tab switch | < 100ms |
| Dashboard aggregate query | < 100ms at 10k transactions |
| Transaction list scroll | 60fps at 1k visible rows |
| Save transaction | < 300ms |
| CSV export | < 2s for 10k entries; use an isolate above 5k |
| Receipt thumbnail decode | bounded to 512px |

Techniques:

- SQL aggregates and indexes, not Dart loops over all rows.
- `ListView.builder` with grouped headers; avoid `shrinkWrap` in long lists.
- `const` widgets and narrow provider watches.
- Cache decoded receipt thumbnails in memory only; do not load full images in lists.
- Use `compute` for CSV generation on large datasets.
- Profile with DevTools before optimizing.

## 16. Testing strategy

Use synthetic data and isolated stores in every suite. Group host tests by feature under `test/` and Android journeys under `integration_test/`. Prefer deterministic fakes and Riverpod overrides. Use mocktail for boundary interactions, clock for date cutoffs and fake_async for debounce and retry timers.

### 16.1 Unit tests

- `Money` parsing, formatting, arithmetic, comparison.
- Every ledger recipe: debits equal credits, roles correct, balances update.
- Account balance formulas for asset/liability/income/expense.
- Net worth, cashflow, per-account flows, day net, percentage change.
- Debt status derivation and sorting.
- Void/replace/undo rules.
- Validators and date helpers.
- CSV row generation.
- Run repeatable randomized sequences of valid posts, edits, reversals and voids. Record the random seed on failure. After every operation check balanced entries, allocation bounds and net worth against an independent model. Rejected operations leave state unchanged.

### 16.2 Data tests

- In-memory Drift database (`NativeDatabase.memory()`).
- Repository streams emit after writes.
- Multi-table writes roll back on failure.
- Migrations from v1 to current.
- Integrity checker passes on seeded data and catches deliberate corruption.
- AR/AP balances equal outstanding principal after active allocations at each cutoff.

### 16.3 Widget tests

- Each screen with fake repositories via `ProviderScope` overrides.
- Happy path, empty state, error state.
- Add Transaction validation, type switching, save disabled state.
- Debt timeline, payment preview, partial settlement and reversal.
- Settings toggles and CSV progress states.
- Semantics labels for icon buttons; tap target sizes.
- Text scale 1.3× no overflow.

### 16.4 Integration tests

- Add expense → appears in list, details, dashboard, accounts.
- Transfer → balances move, cashflow unchanged.
- Lend → receivable appears; settle → card settles, cash increases, receivable decreases.
- Delete with undo restores the ledger.
- Edit amount → original voided, replacement posted, balances correct.
- CSV export produces a file with expected rows (mock share).
- Pay Rp100.000 against Rp320.000, settle the remaining Rp220.000, reverse only the first payment and verify Rp100.000 outstanding after restart. Double-tap Save and verify one posting.
- Test Android Back, tab state, offline first launch, CSV sharing and archive restore. Use a manual device check for native surfaces outside the Flutter test driver.

### 16.5 Component gallery and golden tests

Build a development-only gallery before the feature screens. Use a separate entry point with synthetic fixtures and no live ledger access. Exclude it from release routes and builds. Match the [FigCraft inventory](figcraft-index.md) with selectable component states, including the keypad and backup controls. Keep shared controls in shared/ and single-feature components with their owner.

Exercise long institution names, Rp99.999.999.999, hidden balances, loading, empty and error states, keyboard insets and reduced motion. Test the widths in the [design system](design-system.md) at normal and 1.3x text scale. Verify the light appearance with system dark mode enabled.

Capture deterministic goldens for representative components such as `LedgerRow`, `StatusBadge`, `BalanceBar`, `SegmentedControl`, `SummaryTile`, `PrimaryButton`. Use a fixed 390×844 surface and bundled fonts. Full-screen goldens are optional.

### 16.6 Security and recovery

Use encrypted files on Android in addition to in-memory SQL tests. Check unavailable or wrong keys, missing cipher support, receipt tampering, rejected authentication and concealed recent-app previews. Verify that failures preserve all prior data. Test backup in airplane mode, missed schedules, denied folder access, low storage and interrupted writes. Restore on a clean installation without source keys. Reject a wrong password or damaged archive and verify interrupted restore rolls back. Exercise native authentication, file pickers and background scheduling on a physical phone before a personal release.

### 16.7 Coverage gates

- Exercise every documented money, ledger and allocation rule and branch, including rejection paths. Map each domain example to a named test. Review branch coverage separately from line coverage.
- Require at least 80% line coverage for repositories and 80% for view models, measured as separate groups. Require at least 75% overall for handwritten application code. Exclude generated code. Include untested application files as zero rather than ignoring missing LCOV entries.
- Every screen needs a happy-path widget test and relevant empty, failure and recovery cases. Require all critical security scenarios before release regardless of coverage.
- Review golden changes against FigCraft with fixed fonts, dates and synthetic fixtures. Never refresh baselines merely to clear failures.

## 17. Android environments

Configure two Android product flavors at scaffold time. Use one Flutter codebase and separate application IDs. Keep platform keys, encrypted stores, preferences, scheduled work and output folders isolated. Never run automated tests against the personal ledger.

| Flavor | Install | Behavior |
|---|---|---|
| dev | NoMonai Dev, distinct icon and .dev ID suffix | Synthetic data only. Gallery and explicit demo seeding available in debug builds |
| prod | NoMonai, stable release ID | No gallery, debug tools or demo data, even if a seed flag is supplied |

Verify both installs coexist. Changes or resets in dev must leave prod untouched. Run `flutter run --flavor dev` for normal development. To seed an empty dev store add `--dart-define=NOMONAI_SEED=true`. See [local checks](AGENTS.md#testing-and-quality-gates).

Generate Drift code locally with build_runner. Commit the app lockfile, schema snapshots, migrations and reviewed goldens. Exclude generated Drift Dart files, coverage output, build products, signing material and personal data. Use manual Riverpod providers.

### Personal Android releases

Enable debug and profile variants for dev and release for prod. Never substitute the debug key for a missing release key. Without local signing properties, produce an unsigned inspection artifact only. Build an installable release APK locally with a dedicated private signing key. Keep the keystore and credentials outside source control and maintain a secure offline copy. This key signs app updates and is separate from device encryption keys and archive passwords. Verify the APK signature before installation. Keep the application ID and signing identity stable and increment the Android version code for each update.

Install updates over the existing app. Never uninstall or clear storage to resolve a signature mismatch. Stop and verify the build identity. Before upgrading a real ledger, verify a recent encrypted archive copied off the phone. Test upgrades with synthetic data first.

No Play Console, store bundle or automated publishing is required. If publishing is reconsidered, review signing continuity and migration for existing installations before enrollment.

## 18. Local verification

Run the [local workflow](AGENTS.md#testing-and-quality-gates) before merging. No remote, hosted CI, automatic deployment or Play Store account is required. If CI is introduced later, regenerate Drift files and mirror the local checks without personal signing keys or ledger data.

## 19. Open questions

| Question | Default | Revisit when |
|---|---|---|
| Freezed for domain models? | No; use sealed classes and Drift rows | If copyWith/equality boilerplate grows |
| Desktop dev target? | Optional local only | If it speeds up development without affecting mobile |
| Pagination for transactions? | Load all for MVP | Above 10k rows or if scroll jank appears |
