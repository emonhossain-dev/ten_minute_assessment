<div align="center">

# 📢 Notice 101

**A calm, clear and scannable notice board built with Flutter.**

Unread notices stand out · Tap to expand in place · Instant read with kind rollback

![Flutter](https://img.shields.io/badge/Flutter-Stable-0891B2?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0F2530?logo=dart&logoColor=white)
![State](https://img.shields.io/badge/State-Riverpod-0891B2)
![i18n](https://img.shields.io/badge/Language-EN%20%7C%20বাংলা-E5484D)

</div>

---

## 📑 Table of Contents

1. [Overview](#-overview)
2. [Features](#-features)
3. [Tech Stack](#-tech-stack)
4. [Download APK](#-download-apk)
5. [Getting Started](#-getting-started)
6. [Build the APK Yourself](#-build-the-apk-yourself)
7. [Seeing Every State](#-seeing-every-state)
8. [Project Structure](#-project-structure)
9. [Key Decisions](#-key-decisions)
10. [What I Cut](#-what-i-cut)
11. [With More Time](#-with-more-time)
12. [Screenshots & Demo](#-screenshots--demo)
13. [AI Usage](#-ai-usage)

---

## 🌟 Overview

Notice 101 is a one-screen notice board for students. Unread notices are obvious at a glance, read ones fade back, and tapping a notice expands it **in place** (no detail screen) and marks it read instantly. If the save fails, the notice becomes unread again and a friendly snackbar offers **Retry**.

All data is fictional and served by a fully mocked API, so no server and no API keys are needed.

## ✨ Features

- 🔔 **Unread count badge** that counts down instantly
- 📖 **Tap to expand** a notice in place and mark it read (optimistic update)
- ↩️ **Kind rollback** with a Retry snackbar when a save fails
- ✅ **Mark all read** with exact rollback
- 🔍 **Filters:** All / Unread / category chips, plus search
- 🔄 **Pull to refresh** and skeleton loading
- 🫥 **Empty, error and "You're all caught up" states**
- 🌐 **Bangla and English** (easy_localization)
- 🌗 **Light and dark mode**
- 💾 **Read state survives restart** (shared_preferences)
- 🛡️ **Double-tap protection** on every save

## 🧰 Tech Stack

| Area | Choice |
|---|---|
| Framework | Flutter (latest stable), Dart 3 |
| State management | `flutter_riverpod` + `riverpod_annotation` (codegen) |
| Navigation | `go_router` |
| Networking | `dio` with a mock adapter |
| Models | `freezed` + `json_serializable` |
| Localization | `easy_localization` (EN + BN) |
| Local storage | `shared_preferences` |

## 📲 Download APK

Want to try the app without setting up Flutter? Install the ready-made Android APK:

👉 **[Download the latest APK](https://github.com/emonhossain-dev/ten_minute_assessment/releases/latest)**

1. Open the link on your Android phone and download `app-release.apk`.
2. Open the file and allow **Install unknown apps** if Android asks.
3. Launch **Notice 101**. The first load takes about 5 seconds (skeleton rows are expected).

> The app uses mock data only. No internet, login or API key is needed.

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable, Dart 3 included)
- Android Studio or VS Code with the Flutter extension
- An Android emulator, iOS simulator or a physical device

Check your setup:

```bash
flutter doctor
```

### 1. Clone the repository

```bash
git clone https://github.com/emonhossain-dev/ten_minute_assessment.git
cd ten_minute_assessment
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Generate code (freezed, riverpod, json)

```bash
dart run build_runner build --delete-conflicting-outputs
```

> 💡 This step is required. The generated `*.g.dart` and `*.freezed.dart` files are not committed.

### 4. Run the app

```bash
flutter run
```

To pick a specific device:

```bash
flutter devices
flutter run -d <device-id>
```

> If the `android/` or `ios/` folders are missing, run `flutter create .` once and then repeat step 2.

### Quality checks

```bash
dart format .
flutter analyze
flutter test
```

## 📦 Build the APK Yourself

```bash
flutter build apk --release
```

The file is created at:

```
build/app/outputs/flutter-apk/app-release.apk
```

Smaller APKs per CPU type (recommended for sharing):

```bash
flutter build apk --release --split-per-abi
```

Install directly on a connected phone:

```bash
flutter install
```

## 🎬 Seeing Every State

| State | How to see it |
|---|---|
| ⏳ **Loading** | Open the app. `GET /notices` answers after **5 seconds**, so skeleton rows stay visible. |
| 📭 **Empty** | In `mock_notice_adapter.dart` set `MockApiConfig.returnNotices = false`, then restart. |
| ⚠️ **Error** | Tap the 🐞 bug icon → **Fail next load**, then pull down to refresh. **Retry** works straight away. |
| ↩️ **Rollback** | Tap the 🐞 bug icon → **Fail next save**, then open an unread notice. It turns unread again and a snackbar offers **Retry**. |
| 🎉 **All caught up** | Mark everything read, then open the **Unread** chip. |

> ℹ️ The API is fully mocked, so turning the internet off does not trigger the error state. Use the debug switch instead. It arms **one** failure for the next load or save (no random errors).

## 🗂️ Project Structure

```
lib/
├── core/                  # theme (ColorScheme + AppTokens + AppSpacing), router, di, debug switch, l10n keys
└── features/
    └── notices/
        ├── domain/        # Notice (freezed), NoticeRepository, NoticeFailure
        ├── data/          # NoticeModel (freezed + json), Dio mock adapter, repository impl
        └── presentation/  # Notices notifier (riverpod_annotation), screen, widgets

assets/
├── mock/notices.json          # 12 notices (EN + BN)
└── translations/{en,bn}.json  # easy_localization files
```

`core/di/providers.dart` is the **only** file that wires `data/` to the domain interface, so the screen and the notifier never import the data layer.

## 🧠 Key Decisions

- **Optimistic updates, per-item rollback.** `setRead` flips the item, calls the repository, and on failure flips back only that item (other changes made in the meantime are kept). *Mark all read* rolls back exactly the items it changed.
- **Double-tap protection.** A pending-id set (and a flag for mark-all) ignores a second request while one is in flight.
- **Unread without colour alone.** "New" text badge + bold title + thicker outline. Read cards fade to 62% opacity.
- **Filters are client-side.** The list is fetched once; All / Unread / category / search only filter it, so switching chips never shows the 5 s skeleton again. The repository still supports `?filter=unread`.
- **A notice you just opened stays visible in the Unread tab** until you leave it, so it does not disappear under your finger.
- **Read flags** live in memory inside the mock adapter and are mirrored to `shared_preferences`, so they survive a restart.
- **No raw errors.** Dio errors are mapped to `NoticeFailure` in the repository; the UI only shows localized text.
- **Debug switch arms ONE failure** for the next load or save. No random errors.
- **Theming.** Light and dark theme from `ColorScheme` plus a `ThemeExtension` (`AppTokens`); spacing from `AppSpacing`. No hard-coded colours or user text.

### 🔌 Mock API

| Call | Returns |
|---|---|
| `GET /notices` | `200` with `{ server_time, notices: [...] }` |
| `GET /notices?filter=unread` | `200`, same shape, only `is_read: false` |
| `POST /notices/{id}/read` | `200` with `{ id, is_read: true }` |
| `POST /notices/read-all` | `200` with `{ updated: <count> }` |

## ✂️ What I Cut

- **Real relative times** ("2 h ago"): the data only has a time of day, so the card shows the formatted time (e.g. `4:00 PM` / `বিকাল ৪:০০`).
- **Opening attachments** (no `url_launcher`): the chip shows a snackbar.
- **Widget (UI) tests:** only notifier and model unit tests exist.

## 🔭 With More Time

- Widget and golden tests for the screen (light and dark)
- Real dates in the mock data and relative-time formatting
- Remember the chosen language and filters across restarts
- Open attachments with `url_launcher`

## 📸 Screenshots & Demo

| Notices | Notice opened | Save failed |
|:---:|:---:|:---:|
| ![Notices](screenshots/notices.png) | ![Opened](screenshots/opened.png) | ![Rollback](screenshots/rollback.png) |

| Loading | Empty | Error |
|:---:|:---:|:---:|
| ![Loading](screenshots/loading.png) | ![Empty](screenshots/empty.png) | ![Error](screenshots/error.png) |

🎥 **Screen recording:** [Watch the demo](screenshots/130_secend_record.mp4)

## 🤖 AI Usage

Every prompt used while building this project is logged one by one in **[AI_USAGE_LOG.md](AI_USAGE_LOG.md)**.

---

<div align="center">

Built with 💙 by [Md Emon Hossain](https://github.com/emonhossain-dev)

</div>