# Settings

> V2 design contract · 2027-01-01

Route /settings. Use [Settings and category management](../figcraft-index.md). The footer shows the actual app version and on-device storage note. No profile, sign-in, second accounts-management entry, bank linking or automation controls.

## Groups

| Section | Behavior |
|---|---|
| Preferences | Currency reads IDR. Hide balances by default persists locally. Debt reminders when enabled |
| Management | Categories & Tags, Export Data (CSV), Backup & Restore |
| Security | App lock, off by default |
| About | Privacy Policy, App information, installed version |

Loading failure keeps Back and offers Retry. Show only available capabilities. Explain local data ownership, exported file sensitivity, receipt handling and lack of automatic uploads in Privacy Policy.

## Categories & Tags

Separate Expense and Income. Display pinned choices first and group remaining categories with manual ordering. Two levels maximum. A subcategory belongs to an active root of its own type. Prevent self-parenting, cycles and deeper nesting. Store one category per posting. Parent grouping must not double-count child entries. The wording “Tags” does not add a many-to-many tag model.

Add or edit a unique 1–40 character trimmed name, type, optional parent, curated icon and pin state. Lock type after use. Confirm archive. Keep the name in historical entries and remove it from pickers. Never silently delete or reclassify children. Empty lists offer Add category. Return newly created options to the calling picker.

## CSV

Generate the [journal export](../data-and-persistence.md) locally with progress, failure and retry states. Offer the system share sheet only after successful generation. No automatic upload. CSV cannot restore settings and receipt files.

## Backup and security

- Backup & Restore requires a separate confirmed archive password. Explain that it cannot be recovered. Offer Back up now and Restore. Choose save location, then show date, size and counts. On restore select file, unlock, validate, show counts and currency, warn that the current ledger will be replaced, then require explicit confirmation. Preserve a safety copy. Provide distinct recovery for invalid password, incompatible data and insufficient storage. Cancellation must leave the live ledger intact.
- Automatic backup starts off. Offer Daily, Weekly and Monthly, with Daily preselected during setup. Show the local destination, last verified success and any failure with Retry. Keep Back up now available. No cloud account, upload or Wi-Fi controls.
- Explain that losing the phone also loses backups stored only on it. Suggest copying an encrypted archive to another device or removable storage.
- App lock delegates to Android device authentication, including available biometrics and system credentials. Authenticate to enable or disable. When enabled, lock on cold start and default to immediate re-lock after backgrounding. No NoMonai PIN. Do not store device credentials. Handle unavailable enrollment, failed authentication and cancellation without exposing balances or claiming protection is enabled.

## Later concepts

- [Debt reminders](debts.md) are optional and private on the lock screen. Request permission only after opt-in. A denial must not block the ledger.
