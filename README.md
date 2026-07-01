# Flutter Money Manager

A simple, offline-first personal finance tracker built with Flutter. Record income and expenses, organize them into categories, and see a running account summary — all stored locally on-device with no backend required.

## Features

- **Transactions** — add, edit, and delete income/expense entries with a purpose, amount, category, and date
- **Account summary** — live totals for credits, expenses, and balance, computed from your transaction history
- **Categories** — separate, tabbed lists for income and expense categories; add or delete categories on the fly
- **Swipe & tap gestures** — swipe a transaction to delete it, tap to edit it
- **Offline local storage** — all data is persisted on-device using [Hive](https://pub.dev/packages/hive), no network or account needed
- **Cross-platform** — runs on Android, iOS, macOS, Windows, Linux, and web from a single Flutter codebase

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Flutter (Dart SDK ^3.9.2) |
| Local storage | `hive`, `hive_flutter` — NoSQL key-value boxes, no server |
| State management | Plain `ValueNotifier` / `ChangeNotifier` (no external package) |
| List gestures | `flutter_slidable` |
| Formatting | `intl` (currency in ₹, date formatting) |

## Project structure

```
lib/
├── main.dart                     # App entry point, Hive init & adapter registration
├── models/
│   ├── category/                 # CategoryModel, CategoryType (income/expense)
│   └── transcations/             # TransactionModel
├── db/
│   ├── category/                 # CategoryDb — Hive box CRUD + listenable lists
│   └── transcations/             # TransactionDb — Hive box CRUD + listenable list
└── screens/
    ├── home/                     # App shell, bottom navigation, FAB
    ├── transactions/             # Transaction list, add/edit form
    └── category/                 # Category tabs, list views, add-category popup
```

Data flows through singleton `CategoryDb` / `TransactionDb` classes that wrap Hive boxes and expose `ValueNotifier`-backed lists; screens listen to these via `ValueListenableBuilder` and re-render reactively on every insert/update/delete.

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (compatible with Dart ^3.9.2)
- A configured target: Android/iOS simulator or device, or a desktop/web toolchain

### Setup

```bash
# Install dependencies
flutter pub get

# Generate Hive adapter code (only needed if you change a model's @HiveType/@HiveField)
dart run build_runner build --delete-conflicting-outputs

# Run the app (pick a connected device/emulator, or add -d chrome / -d macos / etc.)
flutter run
```

### Running tests

```bash
flutter test
```

## Notes

- All data is local to the device — uninstalling the app or clearing app data will erase transactions and categories.
- Currency is currently hardcoded to ₹ (INR).