# NoMonai V2 design system

> V2 design contract · 2027-01-01

Use [the FigCraft snapshot](../figcraft/NoMonai-v2.figcraft), [frame index](figcraft-index.md) and reference board 3542. Match the board for shared tokens and the corresponding feature frame for composition. The older HTML and PNGs under design/ are historical. Numbers, app versions, people and bank suffixes are illustrative.

## Flutter foundation

Build NoMonai components on Flutter Material controls. Keep native focus, gestures, semantics and keyboard behavior. Set `ThemeMode.light` even when the device uses dark mode. Ship one light theme with no switcher. Centralize colors, typography, spacing, radii and motion in `app/theme/`. Use `ThemeData` for Material defaults and `ThemeExtension` for additional semantic tokens. Use the palette below for all interactive states.

## Palette

| Token | Hex | Use |
|---|---|---|
| Forest | #123B2C | Primary actions, net-worth and account summary surfaces |
| Income | #196C40 | Positive movement, checks, active navigation |
| Mint | #C2F2CD | Chart and supporting text on forest |
| Sage | #E1EEE4 | Secondary actions, selection, positive emphasis |
| Expense | #BA1A1A | Outgoing, overdue, validation and destructive actions |
| Blush | #FAECEC | Overdue and liability emphasis |
| Ink | #14251E | Primary text |
| Slate | #59665F | Secondary text and inactive icons |
| Canvas | #F7F8F4 | Screen and sheet background |
| Surface | #FFFFFF | Cards, fields and navigation |
| Mist | #EBEFE9 | Dividers, tracks and muted fills |
| Switch | #CCD4CE | Inactive switch track |

Light mode only. Use semantic tokens, not per-screen color definitions. Brand colors stay in locally bundled institution marks. Use a white tile around marks when needed. The chart, initials, and functional outlined icons are data or controls. No gradients, glass, illustrations, emoji, decorative banners or runtime asset requests.

## Type and spacing

Bundle Inter Regular (400) and Semi Bold (600). Use tabular figures for money and aligned dates. Body 14–15, metadata 12–13, control 16, section 18–19, screen title 24, balances 34–39 logical px. Preserve the full monetary value with wrapping or adaptive layout. Reserve uppercase for small labels. English UI with IDR values, Indonesian institution names and Biaya admin.

Design at 390 × 844 logical px. Test at 320 and 360 wide, 390 × 844, 1.3× text and with keyboard and system insets. Center up to 480 wide. Use margins 16, icon gaps 8, card gaps 12, section gaps 24. Card corners 20–26, sheet corners 28, controls pill-shaped. Navigation floats above the bottom safe area. Primary action height 56. Keep scrolling content clear of controls. Draw neither the sample phone status bar nor its home indicator inside the app.

Use Flutter constraints, SafeArea and keyboard insets. On compact phones, stack secondary information below the title before reducing available space for money. Preserve text scaling and touch targets. At wider sizes let cards expand to the content cap. Never scale the entire reference frame to fit.

## Components and accessibility

Use the native FigCraft component sets as the visual inventory. Screens may show a selected variant. Preserve consistent sizing across state changes.

| Set | Variants and obligations |
|---|---|
| Buttons | Primary, secondary, destructive, disabled, loading. One primary commit. Prevent repeat taps |
| Text fields | Default, focused, filled, error. Keep labels and editable input on failure |
| Account rows | Bank, wallet, cash, liability. Identity and masked suffix before right-aligned balance |
| Transaction rows | Expense, income, transfer, debt. Title, context, signed or neutral amount, time |
| Debt cards | Pending, overdue, partial, settled. Label status and describe progress to screen readers |
| Feedback | Success, warning, error, information. Give a recovery action where useful |
| Navigation | Home, Transactions, Accounts, Debts, expanded quick actions. Persist tab state |
| Bottom sheets | Selection, confirmation, input. Respect dismissal, focus return and dirty forms |
| Backup frequency and switch | Daily, weekly, monthly and on/off variants belong to Settings |
| Backup and restore failures | Storage, folder, file and password states share the same recovery layout |

Use the standalone calculator on amount screens. Make controls at least 44 × 44 with semantic labels. Do not communicate meaning by color alone. Body contrast ≥ 4.5:1. Support reduced motion. Prototype transitions use short 160–200 ms fades or ledger expansion. TalkBack must read the same monetary direction and privacy state as the visible UI. Move focus into sheets and restore it on close. Keep the payment action reachable above the keyboard.

### Interactive balance trends

Draw sparklines, comparison bars and repayment progress with Flutter primitives and `CustomPainter`. View models supply exact domain values. Convert to drawing coordinates only for rendering. Press and drag horizontally on a trend to inspect the nearest day. Show its local date and full IDR balance, clamp the label to the chart and clear it on release or cancellation. Preserve vertical scrolling. Provide an accessible summary and previous/next day actions. Mask both visible and spoken amounts when balances are hidden. Handle zero, flat, negative and single-point series without invented movement.

### Motion and feedback

Use Flutter animations and shared `AppMotion` durations. Switch tabs instantly. Allow 100 ms for button presses, 150 ms for balance masking, 180 ms for filters and dialogs, 200 ms for quick actions, ledger expansion and save feedback, 250 ms for sheets, 300 ms for repayment progress and 350 ms for chart reveals. Respect reduced motion and show final values immediately. Never animate balances by counting through intermediate amounts. Conceal private values immediately when masking or backgrounding.

Use native `HapticFeedback` sparingly where supported. Use selection feedback for keypad and filter changes, light impact for quick actions and successful saves, and medium impact for completed settlements or confirmed destructive actions. Emit success feedback only after commit. Avoid stacking effects. Respect device preferences and keep validation errors visible without vibration.

## Local assets

Use bundled Material Symbols Outlined. Store approved bank and wallet marks under `assets/institutions/`. Use local SVG where appropriate and PNG or WebP for raster artwork. Provide initials or generic type icons when artwork is missing. Verify redistribution rights before bundling third-party marks. The FigCraft file is a design reference, not a runtime dependency.

## Shared navigation

Preserve scroll and filters on the four root tabs Home, Transactions, Accounts and Debts. Tapping the center plus dims the current tab and opens Add transaction with Expense, Income, Transfer and Debt. The plus changes to close. Outside tap, close or Back dismisses without posting. The selected type opens a full-screen form, default Expense for a direct untyped route. Only tab roots show floating navigation. Details and settings push above the shell. Sheets return the selection to their caller.

### Android Back

Handle one level per press, starting with the frontmost surface.

1. Dismiss the active dialog, sheet or expanded quick actions without submitting.
2. Return from a pushed screen or form to its caller. For unsaved changes, offer Keep editing and Discard first.
3. At the Transactions, Accounts or Debts root, return directly to Home. Preserve the previous tab's state. Do not retrace tab history.
4. At the unobstructed Home root, let Android handle Back normally.

## Required states

Show loading, data, empty and retryable error states. Keep context, filters and valid inputs on error. A missing record offers Back. Prevent duplicate submissions. Never claim success before commit. Show an explicit cancellation choice for dirty forms. Confirm destructive actions. Examples in the Error recovery and Confirmations sections apply wherever the same failure occurs. No fake data, demo credentials or permission prompts at first launch.

Use local calendar dates, Monday-first grids and English month labels. Today and Yesterday are relative to device local time. Preserve creation-date grouping on timezone changes. Money, as-of calculations, fee treatment and reversal semantics come from the domain model. Redact masked amounts in accessibility labels too.
