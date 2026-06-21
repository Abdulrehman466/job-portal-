# JobPortal — Flutter Job Portal Application

A full-featured, production-style job portal app built with **Flutter**, **Riverpod**, **Firebase**, and **REST APIs**, organized with **Clean Architecture**.

Two experiences in one app:
- **Job seekers** — browse/search/filter jobs, view company profiles, apply with resume upload, track applications, bookmark jobs, get notifications.
- **Recruiters** — post & manage jobs, review applicants, move them through a pipeline, view analytics.

---

## ✨ Features

| Area | Details |
|---|---|
| **Authentication** | Email/password + Google Sign-In via Firebase Auth, role selection (Job Seeker / Recruiter), password reset |
| **Job listings** | Paginated, infinite-scroll feed; Firestore catalogue **merged with a REST API** source (`ExternalJobApiDataSource`) |
| **Advanced filters** | Job type, experience level, salary range, remote-only, category, location, free-text search |
| **Company profiles** | Logo, about, benefits, open positions list |
| **Resume upload** | PDF/DOC/DOCX up to 5MB via `file_picker` → Firebase Storage |
| **Application tracking** | Status pipeline (Applied → Under Review → Shortlisted → Interview → Offered/Rejected) with a visual timeline |
| **Bookmarks** | Instant local toggle (Hive) + background sync to Firestore |
| **Notifications** | Firebase Cloud Messaging (push) + in-app notification center (Firestore-backed) |
| **Recruiter dashboard** | Post/edit jobs, view applicants per job, move applicants through the pipeline |
| **Analytics** | Applications-over-time line chart, pipeline pie chart, applicants-per-job bars (`fl_chart`) |
| **Responsive UI** | Single codebase adapts: bottom nav (mobile) ↔ nav rail (tablet/desktop), 1/2/3-column job grids |
| **Offline support** | Hive cache for jobs; automatic fallback when `connectivity_plus` detects no network, with an offline banner |
| **Dark mode** | Light / Dark / System, persisted via `shared_preferences` |
| **Clean Architecture** | Each feature is split into `domain` (entities/repositories/usecases-level contracts) → `data` (models/datasources/repository impls) → `presentation` (Riverpod providers/screens/widgets) |

---

## 🏗️ Architecture & folder structure

```
lib/
├── core/                     # Cross-cutting: theme, constants, network, errors, utils, shared providers
├── shared/widgets/           # Reusable UI: buttons, fields, empty/error states, offline banner
├── routes/app_router.dart    # go_router config + auth-based redirects
├── features/
│   ├── auth/                 # domain / data / presentation (Firebase Auth + Firestore profile)
│   ├── jobs/                 # Job catalogue: Firestore + REST API + Hive cache, filters, list/detail UI
│   ├── company/               # Company profile read model
│   ├── applications/          # Apply flow, resume upload, application tracking
│   ├── bookmarks/             # Saved jobs (Hive + Firestore sync)
│   ├── notifications/         # FCM + Firestore notification center
│   ├── recruiter/             # Dashboard, post-job form, applicants list, analytics
│   ├── profile/               # View/edit profile
│   ├── settings/              # Theme & notification preferences
│   └── home/                  # Responsive shell (bottom nav / nav rail)
├── firebase_options.dart      # PLACEHOLDER — replace via `flutterfire configure`
├── app.dart
└── main.dart
```

**Data flow per feature**, e.g. Jobs:
`JobListScreen` → `jobListControllerProvider` (Riverpod `StateNotifier`) → `JobRepository` (interface) → `JobRepositoryImpl` → tries `JobRemoteDataSource` (Firestore) + `ExternalJobApiDataSource` (REST/Dio) when online, falls back to `JobLocalDataSource` (Hive) when offline.

Errors are never thrown raw across layers — data sources throw typed `Exception`s, repositories catch them and return a `Result<T>` (`Success` / `Error(Failure)`), and the UI pattern-matches with `.when(success:, failure:)`.

---

## 🧰 Tech stack

- **State management:** flutter_riverpod
- **Routing:** go_router (with auth redirects)
- **Backend:** Firebase Auth, Cloud Firestore, Firebase Storage, Firebase Cloud Messaging
- **REST:** Dio (`core/network/api_client.dart`) — used by `ExternalJobApiDataSource` to demonstrate plain REST API consumption alongside Firebase
- **Offline cache:** Hive
- **Charts:** fl_chart
- **Files:** file_picker, image_picker, open_filex
- **Local persistence:** shared_preferences (theme), Hive (jobs/bookmarks)

---

## ▶️ How to run this project

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) **3.27+ (Dart 3.6+)** — required because the UI code uses the modern `Color.withValues(...)` API and `CardThemeData`. Run `flutter --version` to check; `flutter upgrade` if you're behind.
- A [Firebase](https://console.firebase.google.com/) project (free Spark plan is enough to start)
- Xcode (for iOS/macOS) and/or Android Studio (for Android) installed if targeting mobile
- Node.js (for the Firebase CLI), if you want to deploy rules/indexes

Check your setup:
```bash
flutter doctor
```

### 2. Unzip & install dependencies
```bash
unzip job_portal_app.zip
cd job_portal_app
flutter pub get
```

### 3. Generate the native platform folders
This project ships as pure Dart source (`lib/`, `pubspec.yaml`) plus Firebase rule files, to keep the zip small and platform-neutral. Generate the native Android/iOS/web/desktop folders with:
```bash
flutter create .
```
This is safe — it will **not** overwrite your `lib/` folder or `pubspec.yaml`; it only fills in the missing platform scaffolding (`android/`, `ios/`, `web/`, etc.).

### 4. Firebase setup
1. Install the Firebase & FlutterFire CLIs (one-time):
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
2. Create a project at https://console.firebase.google.com (or reuse one).
3. In the project root, run:
   ```bash
   flutterfire configure
   ```
   This generates a real `lib/firebase_options.dart` (replacing the placeholder in this zip) and drops `google-services.json` / `GoogleService-Info.plist` into the right native folders automatically.
4. In the Firebase console, enable:
   - **Authentication** → Sign-in method → Email/Password, and Google
   - **Firestore Database** → Create database (start in production mode)
   - **Storage** → Get started
   - **Cloud Messaging** (enabled by default once Auth/Firestore are set up)
5. Deploy the included security rules & indexes:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```
   (rule/index files live in `firebase/` and are referenced from `firebase.json` at the project root)

### 5. (Optional) Point the REST API source at a real backend
`lib/features/jobs/data/datasources/external_job_api_datasource.dart` calls a generic `/jobs` REST endpoint via `ApiClient`. Update `AppConstants.baseApiUrl` in `lib/core/constants/app_constants.dart` to point at your own backend or a public job-board API, and adjust the field mapping in `_fromExternalJson` to match that API's response shape. This source is best-effort/supplemental — the app works fully on Firestore alone if you skip this step.

### 6. Run it
```bash
flutter devices            # see what's available
flutter run                # runs on the first connected device/simulator
flutter run -d chrome      # run in a browser
flutter run -d macos       # run as a desktop app (if enabled)
```

### 7. Build release binaries
```bash
flutter build apk --release          # Android APK
flutter build appbundle --release    # Android App Bundle (Play Store)
flutter build ios --release          # iOS (requires macOS + Xcode + signing)
flutter build web --release          # Web
```

### 8. Run tests
```bash
flutter test
```

---

## 🔑 Creating your first recruiter & jobs

1. Sign up in the app and pick **Recruiter** as your role.
2. Recruiters need a `companyId` to post jobs. The quickest way to seed one for testing: in the Firebase console → Firestore, add a document to the `companies` collection (any name), copy its document ID, then add that ID as the `companyId` field on your `users/{yourUid}` document.
3. Open **Recruiter Dashboard → Post a job** to publish your first listing.
4. Sign up a second account as a **Job Seeker** to browse, bookmark, and apply to it.

---

## 🗂️ Notes on what's included vs. left as an exercise

- This is a complete, compiling **architecture and feature set** — not a connected backend. You must run `flutterfire configure` and point at your own Firebase project before it will run end-to-end.
- Push notifications require an FCM server key / Cloud Function (or a third-party trigger) to actually *send* messages — the client-side wiring (`FcmService`, token registration, foreground display) is complete; sending is left to your backend of choice.
- The REST API datasource ships pointed at a placeholder URL — swap in any real job-search API and adjust field mapping.
- `flutter create .` is required once before the first run, to scaffold native folders (kept out of the zip to avoid hundreds of generated boilerplate files going stale across Flutter versions).

---

## 📄 License

Provided as a starter/reference project — use and modify freely for your own product.
"# job-portal-" 
