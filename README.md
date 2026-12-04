# User Feedback Collection App

A production-grade **Flutter** application that lets a device owner sign in with Google, collect structured bug/feedback reports (details, description and media), store them locally in a SQL database, and export everything to a CSV file in the Downloads folder.

> Built for the RemoteWard Flutter Intern Assignment.

<p align="center">
  <img src="docs/screenshots/login.png" width="19%" alt="Login" />
  <img src="docs/screenshots/user_details.png" width="19%" alt="User details" />
  <img src="docs/screenshots/bug_description.png" width="19%" alt="Bug description" />
  <img src="docs/screenshots/media.png" width="19%" alt="Media collection" />
  <img src="docs/screenshots/thank_you.png" width="19%" alt="Thank you" />
</p>

**Demo video:** `docs/demo.mp4` (or add a link here)

---

## Table of Contents
1. [Assignment Requirements Coverage](#assignment-requirements-coverage)
2. [Features](#features)
3. [App Flow](#app-flow)
4. [Architecture](#architecture)
5. [Project Structure](#project-structure)
6. [Tech Stack](#tech-stack)
7. [Getting Started](#getting-started)
8. [Firebase and Google Sign-In Setup](#firebase-and-google-sign-in-setup)
9. [Scoped Storage and MediaStore](#scoped-storage-and-mediastore)
10. [CSV Export](#csv-export)
11. [Release Build and Signing](#release-build-and-signing)
12. [Testing and Code Quality](#testing-and-code-quality)
13. [Design Decisions and Trade-offs](#design-decisions-and-trade-offs)
14. [Troubleshooting](#troubleshooting)
15. [Future Improvements](#future-improvements)

---

## Assignment Requirements Coverage

| # | Requirement | Implementation |
|---|-------------|----------------|
| 1 | Clean, professional, animated UI inspired by modern design (Mobbin) | Material 3 light and dark themes, `flutter_animate` staggered entrances, animated step progress, custom checkmark animation, slide and fade page transitions, haptics, reduced-motion support |
| 2 | Google Sign-In via Firebase Authentication | `firebase_auth` and `google_sign_in` v7 (Credential Manager) |
| 3 | Only the authenticated device owner can use the app | `go_router` redirect guards driven by `AuthBloc`; every feedback route is protected |
| 4 | State management with BLoC | `flutter_bloc`: `AuthBloc`, `FeedbackFlowBloc`, `ExportBloc`. All UI reacts to BLoC states |
| 5 | Local SQL database | `drift` (SQLite) with typed tables, foreign keys, indexes, and a migration strategy |
| 6 | Dedicated database service layer | `DatabaseService` (abstract) and `DriftDatabaseService`. Nothing else touches the database |
| 7 | Dependency Injection | `get_it` composition root in `core/di/injection.dart` |
| 8 | Scoped storage | `MediaStorageService` using Android MediaStore (`media_store_plus`). Media and CSV are saved to Downloads |
| 9 | Screens: Login, User Details, Bug Description, Media Collection, Thank You | All five implemented. Thank You auto-redirects to User Details |
| 10 | Data export to CSV | `ExportFeedbackCsv` use case and `CsvExportService`, saved to `Download/FeedbackApp/` |

---

## Features

- **Google Sign-In** with friendly handling of cancellation, network errors, and missing credentials.
- **User Details** form prefilled from the Google account, with real-time validation.
- **Bug Description** with title and long description, live character counters, and autosave to BLoC state.
- **Media Collection** from gallery or camera (images and videos), with thumbnails, video preview, remove, size and count limits (up to **5 files**, **25 MB** each), and permission-denied handling with an *Open Settings* deep link.
- **Thank You** screen with an animated checkmark, a 3-second countdown, automatic redirect to User Details, and a manual *Submit another* button. The form is reset on redirect.
- **CSV export** of all stored feedback to Downloads, from the User Details app bar.
- **Safe submission**: a double-submit guard, transactional database writes, and rollback of saved media on failure.
- **Discard confirmation** on back navigation when there are unsaved changes.
- **Accessible and responsive**: semantic labels, 48dp touch targets, content width capped at 560 for tablets and landscape.

---

## App Flow

```mermaid
flowchart LR
    A["Login (Google Sign-In)"] --> B["User Details"]
    B --> C["Bug Description"]
    C --> D["Media Collection"]
    D -->|Submit| E["Thank You"]
    E -->|Auto-redirect after 3s| B
    B -.->|Export CSV| F[("Download/FeedbackApp")]
```

---

## Architecture

The app follows **Clean Architecture**, organised feature-first. Dependencies point inward: presentation, then domain, with data implementing domain interfaces.

```mermaid
flowchart TB
    subgraph Presentation
        UI["Pages and Widgets"] --> BLOC["BLoCs"]
    end
    subgraph Domain
        UC["Use Cases"] --> REPO["Repository Interfaces"]
        ENT["Entities"]
    end
    subgraph Data
        IMPL["Repository Implementations"] --> DS["DatabaseService"]
        IMPL --> MS["MediaStorageService"]
        IMPL --> FA["FirebaseAuth Data Source"]
    end
    BLOC --> UC
    REPO -.implemented by.-> IMPL
    DS --> DB[("Drift / SQLite")]
    MS --> STORE[("Android MediaStore - Downloads")]
    FA --> FB[("Firebase Auth")]
```

**Principles**
- The domain layer is pure Dart: entities, repository interfaces, and use cases.
- Errors are modelled as typed `Failure`s (`AuthFailure`, `DatabaseFailure`, `StorageFailure`, `PermissionFailure`, `UnknownFailure`) and returned with `fpdart` `Either`. Nothing is silently swallowed.
- States are immutable (`Equatable`), and events are sealed classes.
- All services are registered in `get_it` and depend on abstractions, so they are easy to mock.
- All user-facing strings come from `AppStrings`, and all colours, spacing, and text styles come from the theme.

---

## Project Structure

```
lib/
├── core/
│   ├── constants/      # AppStrings
│   ├── database/       # Drift tables, AppDatabase, DatabaseService
│   ├── device/         # DeviceInfoService (device_info_plus)
│   ├── di/             # get_it setup (configureDependencies)
│   ├── errors/         # Failure hierarchy
│   ├── router/         # go_router config, guards, transitions
│   ├── storage/        # MediaStorageService (MediaStore)
│   ├── theme/          # Colors, text styles, spacing, radius, themes
│   ├── utils/          # Result helpers, validators, logger, motion utils
│   └── widgets/        # AppButton, AppTextField, AppScaffold, etc.
├── features/
│   ├── auth/           # data / domain / presentation (AuthBloc, LoginPage)
│   ├── feedback/       # data / domain / presentation (FeedbackFlowBloc, 4 screens)
│   └── export/         # CsvExportService, ExportFeedbackCsv, ExportBloc
└── main.dart
test/                   # bloc, repository, and CSV tests
```

---

## Tech Stack

| Area | Packages |
|------|----------|
| State management | `flutter_bloc`, `bloc`, `equatable` |
| Navigation | `go_router` |
| Dependency injection | `get_it` |
| Auth | `firebase_core`, `firebase_auth`, `google_sign_in` |
| Database | `drift`, `drift_flutter` / `sqlite3_flutter_libs` |
| Storage | `media_store_plus`, `path_provider`, `permission_handler` |
| Media | `image_picker`, `video_player` |
| Export | `csv`, `device_info_plus` |
| UI | `flutter_animate`, `google_fonts` |
| Functional / utils | `fpdart`, `uuid`, `intl`, `logger`, `shared_preferences` |
| Testing | `bloc_test`, `mocktail` |

---

## Getting Started

### Prerequisites
- Flutter SDK (stable) and Dart
- Android Studio or the Android SDK
- A **real Android 10+ device** or an emulator with **Google Play** (required for Google Sign-In)
- A Firebase project (see below)

### Install and run
```bash
git clone <your-repo-url>
cd user_feedback_app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<your-web-client-id>
```

---

## Firebase and Google Sign-In Setup

1. Create a project at the [Firebase console](https://console.firebase.google.com).
2. **Authentication, Sign-in method, Google**: enable it and choose a support email.
3. **Project settings, Add app, Android**, with package name `com.example.user_feedback_app`.
4. Get your SHA-1 and SHA-256 fingerprints (from `android/`):
   ```bash
   # Windows PowerShell
   .\gradlew signingReport
   # macOS / Linux
   ./gradlew signingReport
   ```
   Add both fingerprints under **Project settings, Your apps, Add fingerprint**.
5. Download `google-services.json` **after** adding the fingerprints, and place it at `android/app/google-services.json`.
6. Find the **Web client ID**: in `google-services.json`, take the `client_id` of the entry with `"client_type": 3`. It ends in `.apps.googleusercontent.com`.
7. Pass it at run and build time:
   ```bash
   flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<your-web-client-id>
   ```

`google_sign_in` v7 uses Credential Manager and requires the web client ID as `serverClientId`. The web client ID is not a secret.

---

## Scoped Storage and MediaStore

The app is compliant with Android scoped storage (API 29+) and never requests broad storage access.

- **Media** is saved to `Download/FeedbackApp/media/` and the **CSV** to `Download/FeedbackApp/` through the MediaStore API.
- On Android 10+ no `WRITE_EXTERNAL_STORAGE` permission is needed. On API 28 and below, the legacy permission is declared with `maxSdkVersion` and requested only when needed.
- `READ_MEDIA_IMAGES` and `READ_MEDIA_VIDEO` are used on Android 13+, and camera permission is requested only when the user picks *Camera*.
- File name collisions are handled by MediaStore, and the final saved display name and relative path (`Download/FeedbackApp/media/<name>`) are stored in `FeedbackMedia`.
- If saving fails mid-way, files already saved are rolled back and the user sees an error.
- A MediaStore `content://` URI is kept in the database for in-app use, while CSV export writes the readable relative path.

To view the files: **Files app, Downloads, FeedbackApp**.

---

## CSV Export

Tap the **Export** action on the User Details screen. A timestamped file is created:

```
Download/FeedbackApp/feedback_export_YYYYMMDD_HHmmss.csv
```

| Column | Content |
|--------|---------|
| `Device Owner` | Name and email of the authenticated owner who submitted the entry (looked up per row from the local Users table, falling back to current `AuthRepository` user, then raw UID) |
| `User Details` | `Name: ... \| Email: ... \| Phone: ...` |
| `Bug/Issue` | Bug title |
| `User Device` | Real device summary, for example `Manufacturer Model (Android 14, SDK 34)` |
| `Description and Media Links` | Bug description, readable media paths (`Download/FeedbackApp/media/<file>`) separated by `;` (falling back to `contentUri` only if no path is stored), and the ISO 8601 submission time |

Implementation notes: UTF-8 with BOM (opens correctly in Excel), RFC 4180 escaping for commas, quotes, and multi-line text, and a friendly message when there is no data to export.

---

## Release Build and Signing

```bash
flutter build apk --release --dart-define=GOOGLE_SERVER_CLIENT_ID=<your-web-client-id>
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

- If no release keystore is configured, the release build falls back to the **debug** key. This is fine for an assignment, but Google Sign-In then needs the **debug SHA-1** registered in Firebase.
- For a real release keystore, create `android/key.properties` (never commit it or the `.jks` file), register that keystore's SHA-1 in Firebase, and re-download `google-services.json`.

---

## Testing and Code Quality

```bash
flutter analyze
dart format --set-exit-if-changed .
flutter test
```

- **27 tests** covering `AuthBloc`, `FeedbackFlowBloc`, `ExportBloc`, the repository (in-memory Drift database), and CSV generation, including escaping, empty lists, multi-line text, and multi-owner exports.
- Strict analysis: `strict-casts`, `strict-inference`, `strict-raw-types`, and `flutter_lints`. The project has zero analyzer warnings.
- No non-generated file exceeds 250 lines.

---

## Design Decisions and Trade-offs

- **BLoC with a single `FeedbackFlowBloc` scoped to a `ShellRoute`** keeps data across the three steps (including Back navigation) and disposes it when the user signs out.
- **Drift** gives type-safe SQL, transactions, and migrations. The feedback and its media are inserted in a **single transaction**, so a half-saved report is impossible.
- **A database service abstraction** keeps all SQL behind one interface for easy mocking.
- **Per-row owner lookup** from the Users table keeps the CSV correct when several accounts have used the device.
- **Android-first**: scoped storage targets Android. iOS compiles and falls back to app documents storage.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Stuck on the splash screen, `Failed to load FirebaseOptions from resource` | Put `google-services.json` in `android/app/`, check that its `package_name` matches `applicationId`, apply the `com.google.gms.google-services` Gradle plugin, then `flutter clean` and rebuild |
| Google Sign-In fails, "no credential" or error code 10 | Pass `GOOGLE_SERVER_CLIENT_ID`, register the SHA-1 of the key that signed the build, and use a device or emulator with Google Play and a Google account |
| Submit spinner never stops | Check the log for `FOREIGN KEY constraint failed` or an unhandled exception |
| Cannot find the saved files | Open Files, Downloads, FeedbackApp |
| `gradlew` not recognized in PowerShell | Use `.\gradlew signingReport` |

---

## Future Improvements

- A feedback history screen with search and delete
- Cloud sync (Firestore) and offline-first retry
- iOS photo library saving and Files integration
- Localization (l10n) and a manual theme toggle
- Integration and golden tests, plus CI (GitHub Actions)
- Crash reporting (Firebase Crashlytics)

---

## Author

**Keshav** · Submitted for the RemoteWard Flutter Intern Assignment
