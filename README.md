# Contacts Manager App (Offline-First)

An offline-first Contacts Manager built with Flutter and Material 3, backed by a local SQLite database (Drift) and the [DummyJSON Users API](https://dummyjson.com/users).

## Environment

- **Flutter**: `3.50.3` (`stable` channel)
- **Dart**: `3.14.3`
- **Target Platform**: Android (`INTERNET` permission declared in `android/app/src/main/AndroidManifest.xml`)

## Setup & Run

```powershell
# 1. Install dependencies
flutter pub get

# 2. Generate Drift, Freezed, and json_serializable code
dart run build_runner build --delete-conflicting-outputs

# 3. Run on a connected Android device or emulator
flutter run

# 4. Build a debug APK
flutter build apk --debug
```

## Analyze, Test & Coverage

```powershell
# Static analysis
flutter analyze

# Run all unit and widget tests (53 tests)
flutter test

# Generate lcov coverage report
flutter test --coverage
```

- **Approximate Coverage** (measured on hand-written Dart files, excluding generated `*.g.dart` / `*.freezed.dart`):
  - **Overall**: ~**85.1%** (`993 / 1167` lines)
  - **Data & Domain layers** (excluding declarative Drift table definitions): ~**91.8%** (`383 / 417` lines)
- **CI**: GitHub Actions workflow in [.github/workflows/ci.yml](.github/workflows/ci.yml) runs `flutter analyze` and `flutter test` on pushes and pull requests to `main`.

## Architecture

The project uses **feature-first Clean Architecture** (`presentation -> domain -> data`):

```text
lib/
├── app/                         # App shell, Material 3 theme, go_router
├── core/
│   ├── error/                   # Typed sealed AppFailure hierarchy
│   └── network/                 # NetworkInfo abstraction (connectivity_plus)
└── features/contacts/
    ├── domain/                  # Entities (Contact, PendingOperation, SyncStatus) & repository contract
    ├── data/
    │   ├── datasources/         # Drift local DB & Dio remote data source
    │   ├── models/              # Freezed + json_serializable DTOs
    │   ├── repositories/        # Offline-first ContactsRepositoryImpl
    │   └── sync/                # FIFO SyncEngine with exponential backoff
    └── presentation/            # Riverpod providers/controllers, pages, and Material 3 widgets
```

### State Management & Database Choices

- **Riverpod (`flutter_riverpod`)**: Compile-safe dependency injection (`contactsRepositoryProvider`, `syncEngineProvider`), reactive `StreamProvider`s (`visibleContactsStreamProvider`, `contactByIdStreamProvider`, `pendingOperationsStreamProvider`), and `Notifier` controllers (`ContactsListController`, `ContactsSearchController`) that are easily overridden in tests via `ProviderScope`.
- **Drift (`drift` + `sqlite3_flutter_libs`)**: Type-safe SQLite queries and reactive `.watch()` streams so UI widgets read exclusively from local streams. Supports transactional upserts, UUID local primary keys, tombstones, and a persistent sync queue.

### Data Flow

1. **Single Source of Truth**: Widgets never call Dio or SQLite directly; they watch Riverpod `StreamProvider`s backed by Drift.
2. **Pagination & Refresh**: `ContactsListController` fetches pages (`limit=20, skip`) and upserts into Drift. Any row with `syncStatus != synced`, `hasLocalOverride == true`, or `isDeleted == true` is skipped so API refreshes never overwrite local edits or restore deleted contacts.
3. **Offline-First Search**: `ContactsSearchController` debounces input by **350 ms**, queries Drift via `watchSearchContacts(query)` (works offline), and when online hydrates additional matches via `searchRemoteAndCache` with an `isStale` sequence guard to ignore superseded responses.

## Sync Queue & Conflict Handling

- **Local IDs vs Server IDs**: Locally created contacts receive a UUID `localId` and nullable `serverId`. Because DummyJSON simulates writes and can return the same `id` (e.g. `209`) for every new contact, all local references and routes key by `localId`.
- **Tombstones & Local Overrides**: DummyJSON does not persist mutations on the server. `ContactsTable` keeps `hasLocalOverride` and `isDeleted` flags even after `SyncStatus` becomes `synced`, preventing subsequent refreshes from reverting local edits or resurrecting deleted contacts.
- **FIFO Queue & Backoff**: `SyncEngine` starts on app launch and on reconnect (`NetworkInfo.onConnectivityChanged`), enforcing single-flight execution (`_activeSync` guard). Failed retryable operations back off exponentially (`2s`, `4s`, `8s`) up to `maxRetries = 3`, persisting `retryCount` and `nextRetryAt` in `PendingOperationsTable`. After 3 failures (or a non-retryable `4xx`), the contact is marked `Failed` in its row and in the list banner with a **Retry** button, without blocking later queued items.
- **Mid-Sync Connection Drop**: Completed operations are removed from `PendingOperationsTable` immediately after success. On `NetworkFailure` mid-sync, the engine stops cleanly without burning retries so remaining operations resume on reconnect without duplicates.
- **Edit-Then-Delete Conflict Case**:
  - **Synced contact**: Editing queues `update`; deleting the same record offline removes the pending `update` and queues only `delete` (`OperationType.delete`).
  - **Unsynced offline-created contact**: Editing coalesces into the existing `create` operation; deleting removes the local row and cancels the queued `create` so nothing is sent to the server.

## Status, Known Issues & Assumptions

- **Done**: Modules 0–8 (Clean Architecture shell, Material 3 light/dark theme, GoRouter, Drift DB + sync queue, Dio client + typed failures, paginated list + pull-to-refresh + offline first-launch state, 350 ms debounced offline/online search, detail + shared create/edit form + optimistic delete, `SyncEngine` with backoff & single-flight, GitHub Actions CI, and debug APK).
- **Skipped / Out of Scope**: Release signing/Play Store build, conflict merge UI for multi-device edits (single-device offline-first assumed with DummyJSON), and iOS/desktop platform builds (`--platforms=android`).
- **Assumptions & Known Limitations**:
  - `dummyjson.com/users` is a simulated REST API; server-side writes do not persist across refreshes, handled locally via `hasLocalOverride` and `isDeleted` tombstones.
  - Because `contacts_tables.dart` is declarative Drift schema code, it reports `0%` executable line coverage in `lcov` (its generated queries are exercised by `app_database_test.dart`).
