# NoMonai

Local-first personal finance ledger for Android, built with Flutter. Every money
movement is a balanced double-entry transaction, and all data stays on the
device.

The specifications live in [`agents/`](./agents/). Read [`agents/README.md`](./agents/README.md)
and [`agents/AGENTS.md`](./agents/AGENTS.md) before changing code. The V2 design
snapshot is in [`figcraft/`](./figcraft/); `design/` is read-only historical
reference material.

## Current state

M0 scaffold: light V2 theme with bundled Inter and Material Symbols, Riverpod
wiring, GoRouter shell with four tab roots, center quick actions, placeholder
routes for transaction details, add transaction and settings, and dev/prod
Android flavors.

## Requirements

- Flutter stable with Dart 3.x (verified with Flutter 3.47.7 / Dart 3.13.5)
- Android SDK platform 36 and Build Tools 36.0.0 (minimum device API 26)
- JDK 17
- Android NDK matching `flutter.ndkVersion` (28.2.13676358 for this SDK)
- CMake 3.22.1

Install the native tools through Android SDK Manager. Gradle uses the NDK to
strip debug symbols from packaged native libraries, including Flutter itself.
After changing the NDK, run `flutter clean` before rebuilding both flavors.

## Run and verify

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --flavor dev
```

Run on a connected Android device or emulator:

```bash
flutter run --flavor dev
```

Build the production flavor:

```bash
flutter build apk --release --flavor prod
```

Check both universal APKs for unstripped Flutter engines with Python 3:

```bash
python tool/check_apk_symbols.py build/app/outputs/flutter-apk/app-dev-debug.apk build/app/outputs/flutter-apk/app-prod-release.apk
```

For a smaller install, run `flutter build apk --release --flavor prod --split-per-abi`
and choose the APK matching the device ABI from `build/app/outputs/flutter-apk/`.
Use `adb shell getprop ro.product.cpu.abi` to identify a connected phone.

Release builds currently use the local debug signing config; configure personal
release signing outside source control before distributing.

## Android flavors

| Flavor | Label | Application ID | Notes |
|---|---|---|---|
| `dev` | NoMonai Dev | `com.nomonai.nomonai.dev` | Synthetic data only; debug tools and explicit demo seeding |
| `prod` | NoMonai | `com.nomonai.nomonai` | Stable release ID; no debug tools |

The distinct application IDs and labels allow both builds to install side by
side with isolated local data.

## Project layout

```text
lib/
  main.dart            Entry point
  app/                 Bootstrap, app widget, router, shell, theme
  shared/              Reusable widgets
  features/            Feature-first screens and future layers
```

See [`agents/architecture.md`](./agents/architecture.md) for the full layer and
testing contract.
