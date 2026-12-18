# Contacts Manager App (Offline-First)

An offline-first Contacts Manager built with Flutter and Material 3, backed by a local SQLite database (Drift) and the [DummyJSON Users API](https://dummyjson.com/users).

## Environment

- **Flutter**: `3.50.3` (`stable` channel)
- **Dart**: `3.14.3`
- **Target Platform**: Android

## Setup & Run

```powershell
# 1. Install dependencies
flutter pub get

# 2. Generate Drift, Freezed, and json_serializable code
dart run build_runner build --delete-conflicting-outputs

# 3. Run on a connected Android device or emulator
flutter run
```

## Analyze & Test

```powershell
# Static analysis
flutter analyze

# Run all unit and widget tests
flutter test
```

## Architecture (Modules 1–5)

The project uses **feature-first Clean Architecture** (`presentation -> domain -> data`):

```text
lib/
├── app/                         # App shell, Material 3 theme, go_router
├── core/
│   ├── error/                   # Typed sealed AppFailure hierarchy
│   └── network/                 # NetworkInfo abstraction (connectivity_plus)
└── features/contacts/
    ├── domain/                  # Entities (Contact, PendingOperation, SyncStatus) & repository contract
    ├── data/                    # Drift DB & tables, Dio remote source, DTOs, repository implementation
    └── presentation/            # Riverpod providers/controllers, pages, and Material 3 widgets
```

### Key Technology Choices

- **Riverpod (`flutter_riverpod`)**: Provides compile-safe dependency injection (`contactsRepositoryProvider`, `appDatabaseProvider`), reactive stream providers (`contactsStreamProvider`, `visibleContactsStreamProvider`), and clean `Notifier` controllers (`ContactsListController`, `ContactsSearchController`) that are easily overridden in widget and unit tests via `ProviderScope`.
- **Drift (`drift` + `drift_flutter`)**: Gives type-safe SQLite queries and reactive `.watch()` streams so the UI updates automatically whenever local data changes. It also supports transactional upserts, local-UUID primary keys, `hasLocalOverride` / `isDeleted` tombstones (so DummyJSON refreshes never overwrite local edits or restore deleted contacts), and a `PendingOperationsTable` sync queue.

### Data Flow

1. **Single Source of Truth**: UI widgets read exclusively from Drift `StreamProvider`s (`watchContacts()` / `watchSearchContacts()`), never directly from Dio or SQLite tables.
2. **Pagination & Refresh**: `ContactsListController` triggers `fetchNextPage` / `refreshContacts` via `ContactsRepository`. Remote responses are mapped from `ContactDto` and upserted into Drift while preserving any row with `syncStatus != synced`, `hasLocalOverride == true`, or `isDeleted == true`.
3. **Offline-First Search**: `ContactsSearchController` debounces input by **350 ms**, switches `visibleContactsStreamProvider` to `watchSearchContacts(query)` (working fully offline), and when online also calls `searchRemoteAndCache` with an `isStale` sequence guard so superseded responses are ignored.
