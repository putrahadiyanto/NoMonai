# NoMonai — Data and Persistence

> Status: V2 design contract · Last updated: 2027-01-01
>
> Source of truth for the local database, queries, exports, receipts, and migrations. Accounting rules live in [`domain-model.md`](./domain-model.md).

## 1. Storage strategy

- **Engine:** Encrypted SQLite via Drift. Typed queries and reactive reads keep views consistent after atomic ledger writes. Encryption protects financial data in a copied database.
- **Location:** app support directory, e.g. `{appSupport}/nomonai.sqlite`.
- **Mode:** WAL, foreign keys ON.
- **Access:** one `AppDatabase` instance for the app; repositories and services share it.
- **Reactivity:** Drift `watch()` queries drive UI streams.
- **Writes:** multi-table writes use `transaction()` and roll back on failure.
- **No network:** the database never syncs. Export is user-initiated.

### Encrypted open and recovery

Use Drift with an encryption-capable SQLite build from the first persistent write. The sqlite3 build hook selects SQLite3MultipleCiphers. A host test verifies cipher availability. Verify the packaged Android library and encrypted file behavior on device before using real data. Run database work off the UI isolate. Apply the following rules to every connection, including migrations and background workers.

1. Distinguish a new installation from an existing store before creating files. Only for a verified new store, generate a random per-installation database key with a platform cryptographic random generator. Protect it with Android Keystore-backed wrapping. Persist and verify key availability before database creation. Never embed a shared secret or ask for an app PIN.
2. Verify cipher support at runtime in release builds. Apply the key through the supported encryption library before any schema reads, migrations, seeding or ordinary pragmas. Validate access to the schema before publishing the connection to Drift. Never fall back to plaintext.
3. If access fails, stop startup before seeding. Preserve the database, sidecars and key material. Offer retry for temporary unavailability. Never substitute a new key for an existing store, delete files or silently reset. Permanent key loss can make the ledger unrecoverable. Offer restore from an existing password-protected archive independently of the unreadable store. Preserve the original until restore succeeds.
4. Keep keys out of preferences, SQL traces, error messages, logs, exports and backups. Exclude the live store and sidecars from OS backup and transfer. Verify protection of WAL and journal contents and avoid plaintext temporary copies. Protect imported files separately under section 9. CSV exports are plaintext.

After successful encrypted open, configure the connection before migrations:

```sql
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;
```

## 2. Schema v1

All timestamps are UTC epoch milliseconds (`INTEGER`). All money is integer whole rupiah (scale 0) (`INTEGER`). IDs are text UUIDs. Local calendar dates are `TEXT` in `YYYY-MM-DD`.

### 2.1 `ledger_accounts`

```sql
CREATE TABLE ledger_accounts (
  id          TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  type        TEXT NOT NULL CHECK (type IN ('asset','liability','income','expense','equity')),
  subtype     TEXT NOT NULL,
  icon        TEXT NOT NULL,
  institution_key TEXT,
  last_four   TEXT CHECK(last_four IS NULL OR last_four GLOB '[0-9][0-9][0-9][0-9]'),
  is_pinned   INTEGER NOT NULL DEFAULT 0 CHECK(is_pinned IN (0,1)),
  parent_id   TEXT REFERENCES ledger_accounts(id),
  is_system   INTEGER NOT NULL DEFAULT 0 CHECK (is_system IN (0,1)),
  is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0,1)),
  sort_order  INTEGER NOT NULL DEFAULT 0,
  currency    TEXT NOT NULL DEFAULT 'IDR' CHECK (currency = 'IDR'),
  created_at  INTEGER NOT NULL,
  updated_at  INTEGER NOT NULL
);

CREATE INDEX idx_accounts_type ON ledger_accounts(type, is_archived);
CREATE UNIQUE INDEX idx_accounts_name_active
  ON ledger_accounts(type, lower(name))
  WHERE is_archived = 0;
```

System rows:

| id | name | type | subtype | is_system |
|---|---|---|---|---|
| `sys-ar` | Accounts Receivable | asset | receivable | 1 |
| `sys-ap` | Accounts Payable | liability | payable | 1 |
| `sys-equity` | Opening Balance Equity | equity | equity | 1 |

Also seed sys-fee (Biaya admin, expense) and, for reconciliation, sys-adjustment (Adjustment Equity, equity). Exclude system accounts from pickers. Use stable institution keys, bundled local artwork and only the optional last four digits. Parent categories must be roots of the same type. Reject cycles and a third level. Pin and sort within the group.

System IDs may be stable constants. They are never shown in user management.

### 2.2 `transactions`

```sql
CREATE TABLE transactions (
  id                     TEXT PRIMARY KEY,
  entry_number           INTEGER NOT NULL UNIQUE,
  type                   TEXT NOT NULL CHECK (type IN (
                           'expense','income','transfer',
                           'debt_lending','debt_borrowing',
                           'debt_settlement_receivable','debt_settlement_payable',
                           'opening_balance','adjustment','debt_offset')),
  occurred_at            INTEGER NOT NULL,
  occurred_local_date    TEXT NOT NULL,
  title                  TEXT NOT NULL,
  notes                  TEXT,
  amount_minor           INTEGER NOT NULL CHECK (amount_minor > 0),
  currency               TEXT NOT NULL DEFAULT 'IDR' CHECK (currency = 'IDR'),
  status                 TEXT NOT NULL CHECK (status IN ('cleared','reconciled','voided')),
  audit_ref              TEXT NOT NULL UNIQUE,
  transfer_method        TEXT,
  adjustment_reason      TEXT,
  replaces_transaction_id TEXT REFERENCES transactions(id),
  created_at             INTEGER NOT NULL,
  updated_at             INTEGER NOT NULL,
  voided_at              INTEGER
);

CREATE INDEX idx_tx_occurred ON transactions(occurred_at DESC);
CREATE INDEX idx_tx_local_date ON transactions(occurred_local_date DESC);
CREATE INDEX idx_tx_type_status ON transactions(type, status);
CREATE INDEX idx_tx_status_date ON transactions(status, occurred_local_date);
```

`entry_number` is allocated inside the write transaction:

```sql
SELECT COALESCE(MAX(entry_number), 0) + 1 FROM transactions;
```

Do not use SQLite `AUTOINCREMENT` on a non-primary key. Allocate under the same transaction and retry once on a unique conflict.

### 2.3 `ledger_entries`

```sql
CREATE TABLE ledger_entries (
  id                TEXT PRIMARY KEY,
  transaction_id    TEXT NOT NULL REFERENCES transactions(id),
  ledger_account_id TEXT NOT NULL REFERENCES ledger_accounts(id),
  role              TEXT NOT NULL CHECK (role IN (
                      'primary','counter','category','receivable','payable','equity','fee')),
  debit_minor       INTEGER NOT NULL DEFAULT 0 CHECK (debit_minor >= 0),
  credit_minor      INTEGER NOT NULL DEFAULT 0 CHECK (credit_minor >= 0),
  memo              TEXT,
  created_at        INTEGER NOT NULL,
  CHECK ((debit_minor > 0 AND credit_minor = 0)
      OR (credit_minor > 0 AND debit_minor = 0))
);

CREATE INDEX idx_entries_account ON ledger_entries(ledger_account_id);
CREATE INDEX idx_entries_transaction ON ledger_entries(transaction_id);
```

Ledger entries are append-only. The app never updates or deletes them. Voiding happens on the parent transaction.

### 2.4 `counterparties`

```sql
CREATE TABLE counterparties (
  id          TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  phone       TEXT,
  initials    TEXT NOT NULL,
  note        TEXT,
  is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0,1)),
  created_at  INTEGER NOT NULL,
  updated_at  INTEGER NOT NULL
);

CREATE UNIQUE INDEX idx_counterparties_name_active
  ON counterparties(lower(name))
  WHERE is_archived = 0;
```

`initials` is derived on write: first letters of up to two words, uppercase, max 2 characters.

### 2.5 `debt_items`

```sql
CREATE TABLE debt_items (
  id                        TEXT PRIMARY KEY,
  counterparty_id           TEXT NOT NULL REFERENCES counterparties(id),
  direction                 TEXT NOT NULL CHECK (direction IN ('receivable','payable')),
  description               TEXT NOT NULL,
  amount_minor              INTEGER NOT NULL CHECK (amount_minor > 0),
  due_date                  TEXT,
  status                    TEXT NOT NULL CHECK (status IN ('open','settled','voided')),
  opened_transaction_id     TEXT NOT NULL REFERENCES transactions(id),
  opened_at                 INTEGER NOT NULL,
  created_at                INTEGER NOT NULL,
  updated_at                INTEGER NOT NULL
);

CREATE INDEX idx_debts_direction_status_due ON debt_items(direction, status, due_date);
CREATE INDEX idx_debts_counterparty ON debt_items(counterparty_id, direction, status);
CREATE UNIQUE INDEX idx_debts_opened_tx ON debt_items(opened_transaction_id);
CREATE TABLE debt_allocations (
  transaction_id TEXT NOT NULL REFERENCES transactions(id),
  debt_item_id TEXT NOT NULL REFERENCES debt_items(id),
  amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
  PRIMARY KEY(transaction_id, debt_item_id)
);
CREATE INDEX idx_allocations_item ON debt_allocations(debt_item_id, transaction_id);
```

`opened_at` is copied from the principal transaction's `occurred_at` so as-of queries do not need a join.

### 2.6 `receipts`

```sql
CREATE TABLE receipts (
  id             TEXT PRIMARY KEY,
  transaction_id TEXT NOT NULL UNIQUE REFERENCES transactions(id),
  file_name      TEXT NOT NULL,
  stored_path    TEXT NOT NULL,
  size_bytes     INTEGER NOT NULL CHECK (size_bytes > 0),
  mime_type      TEXT NOT NULL,
  ocr_status     TEXT NOT NULL DEFAULT 'none' CHECK (ocr_status IN ('none','verified','failed')),
  created_at     INTEGER NOT NULL
);

CREATE INDEX idx_receipts_transaction ON receipts(transaction_id);
```

One receipt per transaction in MVP. A future version may allow multiple attachments by removing the unique constraint and adding an `is_primary` flag.

### 2.7 `app_settings`

```sql
CREATE TABLE app_settings (
  id                  INTEGER PRIMARY KEY CHECK (id = 1),
  hide_balances INTEGER NOT NULL DEFAULT 0 CHECK(hide_balances IN (0,1)),
  base_currency       TEXT NOT NULL DEFAULT 'IDR' CHECK (base_currency = 'IDR'),
  share_to_save       INTEGER NOT NULL DEFAULT 0 CHECK (share_to_save IN (0,1)),
  parse_notifications INTEGER NOT NULL DEFAULT 0 CHECK (parse_notifications IN (0,1)),
  last_reconciled_at  INTEGER,
  created_at          INTEGER NOT NULL,
  updated_at          INTEGER NOT NULL
);
```

Seed one row with `id = 1` on first open.

### 2.8 Write contract

This is a pre-scaffold baseline. Never reinterpret a legacy foreign-currency database as IDR. Reject incompatible snapshots. Future shipped changes require versioned migration tests. Store the transfer principal once. Derive any fee from the fee leg, with no redundant balance column. Require method only for the relevant transfer flow, reason on adjustment and no user-selected category on transfer. One transaction owns all entries, allocations and state changes. Validate against [posting rules](domain-model.md) inside the write lock. Retain allocations on reversal, recompute affected statuses and invalidate every dependent stream. Device credentials, biometric material and archive passwords must never be stored in these tables.

### 2.9 Not in v1

- `regex_rules` — post-MVP automation.
- `audit_events` — transaction status/timestamps are enough for MVP.
- `budgets`, `goals`, `recurring_rules`, `exchange_rates` — post-MVP.
- `attachments` beyond one receipt per transaction.

Do not create empty tables "for later". Add them with a migration when the feature ships.

## 3. DAOs

| DAO | Responsibilities |
|---|---|
| `AccountDao` | Account CRUD, balances, monthly flows, account list |
| `CategoryDao` | Category CRUD, usage counts, picker lists |
| `TransactionDao` | List queries, detail queries, dashboard aggregates, entry inserts |
| `DebtDao` | Debt groups, open items, settlement updates, as-of queries |
| `SettingsDao` | Singleton read/update |
| `ReceiptDao` | Receipt metadata CRUD |

DAOs return typed Drift rows or view models. They do not contain UI strings or formatting.

## 4. Key queries

### 4.1 Account balances as of an instant

```sql
SELECT
  la.id,
  la.name,
  la.type,
  la.subtype,
  la.is_system,
  la.is_archived,
  COALESCE(SUM(CASE WHEN t.status != 'voided' AND t.occurred_at <= :asOf
                    THEN le.debit_minor ELSE 0 END), 0) AS debits,
  COALESCE(SUM(CASE WHEN t.status != 'voided' AND t.occurred_at <= :asOf
                    THEN le.credit_minor ELSE 0 END), 0) AS credits
FROM ledger_accounts la
LEFT JOIN ledger_entries le ON le.ledger_account_id = la.id
LEFT JOIN transactions t ON t.id = le.transaction_id
GROUP BY la.id;
```

Then in Dart:

```dart
raw = debits - credits;
assetBalance = raw;
liabilityBalance = -raw; // positive magnitude
```

Do not sum in Dart across all entries; the SQL aggregate is indexed and bounded.

### 4.2 Dashboard aggregates

Run one aggregate query for accounts and one for income/expense, plus one for debt items:

```sql
-- Income and expenses for the selected month
SELECT la.type, SUM(le.debit_minor) AS debits, SUM(le.credit_minor) AS credits
FROM ledger_entries le
JOIN ledger_accounts la ON la.id = le.ledger_account_id
JOIN transactions t ON t.id = le.transaction_id
WHERE t.status != 'voided'
  AND t.occurred_local_date >= :monthStart
  AND t.occurred_local_date <= :monthEnd
  AND la.type IN ('income','expense')
GROUP BY la.type;
```

```sql
-- Historical outstanding principal, even for items now fully settled
WITH paid AS (
 SELECT a.debt_item_id, SUM(a.amount_minor) AS applied
 FROM debt_allocations a JOIN transactions t ON t.id=a.transaction_id
 WHERE t.status <> 'voided' AND t.occurred_at <= :asOf
 GROUP BY a.debt_item_id
), balances AS (
 SELECT d.direction,d.counterparty_id,d.amount_minor-COALESCE(p.applied,0) AS remaining
 FROM debt_items d JOIN transactions o ON o.id=d.opened_transaction_id
 LEFT JOIN paid p ON p.debt_item_id=d.id
 WHERE o.status <> 'voided' AND d.opened_at <= :asOf
)
SELECT direction,SUM(remaining) AS total,COUNT(DISTINCT counterparty_id) AS people
FROM balances WHERE remaining>0 GROUP BY direction;
```

### 4.3 Transaction list rows

One result per transaction. Join primary, counter, category and fee entries by role. Resolve debt context via principal or a distinct transaction-to-person projection over allocations. Use EXISTS for matching account or category rather than joining all legs to all allocations. A split payment must not multiply day totals or CSV rows. Apply all constraints before pagination and aggregate day totals over the full filtered set. Order by occurred_at descending then entry_number descending. Use inclusive local-date bounds and the positive header amount for range filters. Match either side of transfers.

### 4.4 Transaction detail

Fetch:

1. The transaction row.
2. All ledger entries joined to accounts/categories, ordered by debit side first.
3. The linked debt item and counterparty, if any.
4. The receipt, if any.

The detail view model resolves role labels:

- `category` + account type → `Food & Drink (Expense)`
- `primary` + asset → `BCA Checking (Asset)`
- `receivable` → `Accounts Receivable (Asset)`
- `payable` → `Accounts Payable (Liability)`
- `equity` → `Opening Balance Equity (Equity)`

### 4.5 Debt groups

Use remaining balances from §4.2. Group by person and direction. Show overdue first, then upcoming dates ascending, then undated. Settled history uses the last active allocation time. Reverse by excluding only the voided payment. Invalidate reports, lists, account balances, people and reminders together.

### 4.6 Search

```sql
SELECT DISTINCT t.id FROM transactions t
JOIN ledger_entries p ON p.transaction_id=t.id AND p.role IN ('primary','counter')
JOIN ledger_accounts pa ON pa.id=p.ledger_account_id
LEFT JOIN ledger_entries c ON c.transaction_id=t.id AND c.role IN ('category','fee')
LEFT JOIN ledger_accounts ca ON ca.id=c.ledger_account_id
LEFT JOIN debt_allocations a ON a.transaction_id=t.id
LEFT JOIN debt_items d ON d.id=a.debt_item_id OR d.opened_transaction_id=t.id
LEFT JOIN counterparties cp ON cp.id=d.counterparty_id
WHERE t.status != 'voided'
  AND (
    lower(t.title) LIKE :q OR
    lower(COALESCE(t.notes,'')) LIKE :q OR
    lower(COALESCE(ca.name,'')) LIKE :q OR
    lower(COALESCE(pa.name,'')) LIKE :q OR
    lower(COALESCE(cp.name,'')) LIKE :q
  )
```

Escape `%`, `_`, and `\` in user input. Wrap the term in `%...%` after escaping. Debounce 250ms in the controller.

## 5. Streams and invalidation

- Use `select(...).watch()` for lists and aggregates.
- A write inside `transaction()` invalidates all affected stream queries automatically.
- Do not manually re-fetch after a write.
- If a stream is expensive, use `distinct()` and a typed view model.
- Close streams when the provider is disposed (`autoDispose`).

## 6. Migrations

- `schemaVersion = 1` at launch.
- Every schema change increments the version and adds an `onUpgrade` step.
- Migrations are additive: add tables/columns/indexes; do not drop user data.
- Backfill new non-null columns in the migration before enforcing constraints.
- Test migrations with Drift's schema tools when v2 ships.
- Never run destructive SQL on user data.
- If a migration fails, abort and show a clear error state; do not continue with a partially migrated database.

## 7. Seed data

`SeedService` runs only when all of these are true:

- Android dev flavor only
- `kDebugMode`
- `AppFeatures.debugSeed`
- The database has no user accounts and no transactions

It must:

1. Insert system accounts if missing.
2. Create demo accounts through the repository/ledger service, not raw inserts.
3. Create categories.
4. Post coherent transactions with relative dates.
5. Create counterparties and debt items through `LedgerService`.
6. Pass the integrity checker.

Do not ship seed data in release builds. Do not include real names, receipt files, or personal data.

Suggested demo shape:

- Assets: BCA Checking, Gopay, Cash
- Liabilities: Visa Credit Card, Car Loan
- Receivables: Sari (2 items, one overdue), Andi (1 pending), Budi (1 settled)
- Payables: Citra (1 open)
- Transactions: groceries, coffee, payroll, transfer, gas, subscription, shopping, debt principal, settlement
- Dates relative to today so Today/Yesterday groups render

The mock screenshots' numbers are illustrative and inconsistent. Prefer a coherent ledger over pixel-matching mock totals.

## 8. CSV export

### 8.1 Format

One row per ledger entry, including voided transactions for audit.

Columns, in order:

```
entry_number,audit_ref,date,time,type,status,description,notes,
account_name,account_type,account_subtype,category_name,counterparty,
debit,credit,currency,receipt_file
```

| Column | Value |
|---|---|
| `entry_number` | Integer |
| `audit_ref` | `tx_...` |
| `date` | `YYYY-MM-DD` local |
| `time` | `HH:mm:ss` local |
| `type` | DB transaction type |
| `status` | `cleared`, `reconciled`, or `voided` |
| `description` | Transaction title |
| `notes` | Escaped text or empty |
| `account_name` | Ledger account name for this entry |
| `account_type` | `asset`, `liability`, `income`, `expense`, `equity` |
| `account_subtype` | Account subtype |
| `category_name` | Category name if the entry is a category role, else empty |
| `counterparty` | Counterparty name if linked, else empty |
| `debit` | Whole IDR digits, e.g. `123450`, or empty |
| `credit` | Whole IDR digits, or empty |
| `currency` | `IDR` |
| `receipt_file` | File name or empty |

### 8.2 Rules

- UTF-8 with BOM for spreadsheet compatibility.
- RFC 4180 quoting: wrap fields containing commas, quotes, or newlines; double internal quotes.
- Amounts have no symbol, decimals or grouping. Export fee legs under Biaya admin. Neutralize spreadsheet formulas in user text without changing numeric fields.
- Sort by `occurred_at`, then `entry_number`, then `ledger_entry.id`.
- File name: `nomonai_ledger_YYYYMMDD_HHMMSS.csv`.
- Write to a temporary file in the cache directory, then invoke `share_plus`.
- Show progress in Settings; success and failure states.
- Use `compute` for datasets above 5,000 entries.
- Never upload automatically.
- If the integrity checker fails, block export and show an error.

## 9. Receipt storage

- Root: `{appSupport}/receipts/`.
- Path: `receipts/{transactionId}/{uuid}.enc`.
- Encrypt each import with a maintained authenticated encryption library, a separate device-protected receipt key and a unique nonce per encryption. Keep filenames and MIME metadata in the encrypted ledger. Never retain picker paths.
- Authenticate before displaying in the internal viewer. On failure, preserve the file and show a recovery error. Clear decoded previews on lock and remove app-owned plaintext temporary files on completion, cancellation, failure and next startup.
- Sanitize the display file name; keep the original name for UI.
- Allowed types: JPEG, PNG, HEIC, PDF.
- Max size: 10 MB. Reject larger with a clear message.
- Store `size_bytes` and `mime_type`.
- Thumbnails: decode at max 512px; cache in memory.
- Remove: delete metadata and the file when the user removes an attachment.
- Void: keep the file for audit.
- Replacement: re-encrypt the attachment with a fresh nonce in the new transaction directory and delete the old metadata only if the old transaction is voided and no longer needs the file. In practice, copy and keep both until a cleanup job exists.
- Orphan cleanup: debug-only tool; never run automatically in release.

## 10. Settings storage

- One `app_settings` row, seeded on first open.
- Base currency is read-only IDR. Persist hide_balances. No profile, bank login or full account number.
- `share_to_save` and `parse_notifications` persist even when the feature flag is off, so a future release can honor them. Do not show the toggles while automation is hidden.
- `last_reconciled_at` is nullable and not set by manual entry. Seed/import may set it.
- Never store database keys or credentials in app_settings.

## 11. Password-protected backup and restore

CSV is a journal export and cannot restore a database. A portable .nomonai archive contains:

- A consistent database snapshot protected by the archive password and readable without the source device key. Restore under a fresh destination key and keep the previous key available for rollback until activation succeeds.
- All referenced receipts from the same snapshot. Protect them under archive encryption independently of device keys. Re-encrypt them with a fresh destination receipt key on restore.
- A manifest with schema version, app version, and checksum.

Require a separate confirmed archive password. No fallback to app lock or password recovery. Use an established authenticated encryption implementation with password-based key derivation. Select the library and versioned format during stack review. Protect manifest, settings, database and receipt bytes. Do not persist passwords or log financial material.

Restore into isolated staging. Reject unsafe paths, unsupported versions, invalid authentication, corrupt data, missing receipts, integrity failures and insufficient space before touching live data. Show verified counts, date and currency. Require explicit confirmation, preserve a private safety copy, suspend writes and atomically activate the complete dataset. Recover the old dataset on interruption. Reopen, validate and refresh streams before success. Keep staged databases encrypted throughout backup and restore. Exclude credentials, key material and device-specific preferences. Never import another device's credentials, notification permissions or lock enrollment.

### Automatic local backups

Use the same portable password-protected archive and validation as Back up now. Require explicit opt-in and a verified writable local destination. Never select a cloud provider or silently redirect writes. Keep automatic archives out of OS cloud backup. Explain when a destination is app-private and may be lost on uninstall.

During setup protect the backup key separately using device secure storage. Retain no password. Each archive must restore with the archive password alone on a fresh device. If keys or local access are unavailable, defer safely and show the overdue state. Disabling automatic backup cancels pending work and removes unattended key access without deleting archives.

Skip unchanged data. Serialize backup and restore jobs. Write a new archive, verify it, then mark success. Preserve the previous good copy on interruption, failed validation or insufficient space. Retry overdue work when possible. Never prune manually saved archives.

## 12. Integrity checks

Implement `LedgerIntegrityChecker` with these queries:

1. Transactions where `SUM(debit) != SUM(credit)` or `SUM(debit) = 0`.
2. Ledger entries with both sides zero or both positive.
3. Non-voided transactions with fewer than two entries.
4. Orphan ledger entries.
5. AR balance vs open receivable items as of now.
6. AP balance vs open payable items as of now.
7. Missing principal or invalid allocations, wrong person/direction, overpayment, mismatched allocation sums, unbalanced fee splits and invalid replacement chains.
8. Duplicate `entry_number` or `audit_ref`.
9. Multiple receipts for one transaction.
10. Account type changed after entries exist (detect via audit or reject at write time).

Return `List<IntegrityIssue>` with severity, code, message, and entity ID. Run in debug on startup and in every repository/integration test. Never auto-fix.

## 13. Testing the data layer

- Use `NativeDatabase.memory()` for fast tests.
- Enable foreign keys in the test database.
- Test every DAO query against a small fixture.
- Test stream invalidation after writes.
- Test rollback: force a failure after the transaction insert and assert no entries/debt items remain.
- Test the integrity checker on a valid seed and on deliberately corrupted rows.
- Test CSV output with commas, quotes, newlines, empty fields, and voided rows.
- Test encrypted import, tamper rejection, removal and cleanup. Restore an archive on a fresh device without source keys and verify receipts, allocations and balances. Test wrong passwords, interrupted restores and rollback.
- Test migrations from each previous schema version once v2 exists.

## 14. Security and privacy

- The database and receipts are inside the app sandbox.
- Require encrypted database storage from first launch. See the encrypted open and recovery contract in section 1.
- Android: disable auto-backup or exclude `nomonai.sqlite`, `-wal`, `-shm`, and `receipts/`.
- Release Android manifest: no `INTERNET` permission.
- Do not log amounts, notes, names, or file paths in release.
- CSV export is explicit and goes through the share sheet; the user chooses the destination.
- No third-party SDKs that read the database.

## 15. Implementation questions

| Question | Default | Revisit when |
|---|---|---|
| Cipher integration | SQLite3MultipleCiphers candidate | Verify native builds and key lifecycle before M1 acceptance |
| Transaction pagination | Load all for MVP | Above 10k rows or visible jank |
| Multiple receipts per transaction | No | If users attach statements plus receipts |

| Voided row retention | Keep forever | If database size becomes an issue |
| Category hierarchy | Two levels via parent_id | Reject deeper nesting |
| Multi-currency schema | `currency` column present, IDR only | When exchange rates ship |
