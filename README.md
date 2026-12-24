# uthme2

Unofficial companion app for University of Thessaly (UTH) students. It tracks grades from the university portal and browses the university restaurant menus. Built with Flutter, targeting Android, iOS, web, Linux, macOS and Windows.

## Features

- **Grades**: grades grouped by semester, with the average calculated either ECTS weighted or as a plain mean (toggleable)
- **Stats**: passed course count, total ECTS and most recent grade update
- **Restaurant menus**: pick a university restaurant and browse its menu by date, split into breakfast, lunch and dinner with serving hours
- **Menus without an account**: the menu section is reachable straight from the login screen
- **Android home screen widget**: grade stats on the home screen with tap to refresh
- **In-app updates (Android)**: offers a newer GitHub release at app start, downloads it and opens the installer
- **Bilingual**: English and Greek, following the system language or an explicit choice
- **Persistent login**: credentials stored encrypted on device, so the app opens straight to the grades screen

## Requirements

| Tool | Version |
|---|---|
| Flutter | 3.44.2 (stable) |
| Dart SDK | ^3.11.4 |
| JDK | 17 (needed for Android builds) |

## Getting started

```bash
flutter pub get
flutter run
```

Other targets:

```bash
flutter run -d chrome     # web
flutter run -d linux      # Linux desktop
flutter build apk         # Android release APK
flutter build web         # web release bundle
```

## Project layout

```
lib/
├── main.dart          Entry point. Reads stored credentials and seeds locale
│                      plus average mode before the first frame
├── models/            Grade, GradeStats, UniversityRestaurant, RestaurantMenu*
├── providers/         Riverpod state (grades, average mode)
├── screens/           Login, Grades, Menu, Settings
├── services/          API client and Android widget bridge
├── theme/             Colors, radii, text styles
├── widgets/           Grade ring, home widget card
└── l10n/              ARB translation files, locale controller and
                       generated localization Dart files
```

State management is Riverpod throughout. `gradesProvider` is an auto disposing `AsyncNotifierProvider` that owns fetching and refresh. Locale and average mode are `NotifierProvider`s that persist their value to secure storage.

## Backend

The app talks to a REST API. The base URL lives in `lib/services/api_service.dart`:

```
https://manraf.duckdns.org:4242/api
```

| Endpoint | Method | Purpose |
|---|---|---|
| `/get-grades` | POST | Validates credentials and returns grades, or a `taskId` for an async scrape |
| `/task-status/{taskId}` | GET | Polled while the backend scrapes the university portal |
| `/restaurants` | GET | Lists university restaurants |
| `/restaurants/{id}/menu` | GET | Menu for a `start` to `end` date range |
| `/user/preference` | POST | Saves the preferred restaurant for a user |
| `/exams` | POST | Upcoming exams of the user's open courses, with the official timetable link |

Grade fetching can be asynchronous. When `/get-grades` returns a `taskId`, the client long polls `/task-status/{taskId}` every 2.5 seconds and gives up after 2 minutes.

## Credential storage

`flutter_secure_storage` holds the following keys:

| Key | Contents |
|---|---|
| `username` | UTH portal username |
| `password` | UTH portal password |
| `app_locale` | `en`, `el`, or absent to follow the system |
| `grade_average_weighted` | Whether the average is ECTS weighted (defaults to true) |
| `preferred_restaurant_id_<username>` | Preferred restaurant per user |
| `preferred_restaurant_id` | Legacy key, read as a fallback |

Credentials are stored encrypted on device and sent to the API, which authenticates against the university portal on the user's behalf.

## Localization

Two locales exist: English (`lib/l10n/app_en.arb`) and Greek (`lib/l10n/app_el.arb`). `app_en.arb` is the template.

To add a string, add the key to **every** ARB file in alphabetical order, then regenerate:

```bash
flutter gen-l10n
```

The generated `lib/l10n/app_localizations*.dart` files are committed, so regenerate and commit them whenever an ARB file changes. A regular `flutter run` or `flutter build` also regenerates them, since `generate: true` is set in `pubspec.yaml`.

## Theming

Material 3 with light and dark schemes following the system setting. The "Aegean Citrus" palette lives in `lib/theme/app_theme.dart` (coral `#FF5436`, teal `#0FB5A8`, amber `#FFC53D`). JetBrains Mono, pulled through `google_fonts`, is used for grades, stats and dates.

## App icons

Masters live in `assets/logo/`. After changing them, regenerate every platform's icons:

```bash
dart run flutter_launcher_icons
```

## Android home screen widget

Built on the `home_widget` plugin. The native side is `android/app/src/main/kotlin/com/example/uthme2/GradeWidgetProvider.kt` with its layout in `android/app/src/main/res/layout/grade_widget.xml`. The Flutter side renders through `lib/widgets/widget_card.dart` and `lib/services/widget_service.dart`.

## Development

```bash
flutter analyze           # static analysis, the CI baseline is zero warnings
dart format lib/ test/    # formatting
flutter test              # tests
flutter clean             # drop build artifacts
```

Lints come from `package:flutter_lints` via `analysis_options.yaml`.

## Continuous integration

`.github/workflows/android-build.yml` runs on every push and pull request to `main`, and on manual dispatch. It pins Flutter 3.44.2 and JDK 17, runs `flutter analyze`, builds a release APK and uploads it as the `uthme2-release-apk` artifact. These artifacts are for testing: they are debug-signed and expire after 90 days.

## Releasing

`.github/workflows/android-release.yml` is manual dispatch only. It takes a `tag` input (`vX.Y.Z`) plus an optional pre-release flag, then builds a signed universal APK, attaches it to a new GitHub Release and generates notes from the commit log. The tag drives `--build-name`, and the workflow run number drives `--build-number`, so `pubspec.yaml` never needs bumping by hand.

The app updates itself from the latest full release, so pre-releases reach nobody automatically. It needs the asset name `uthme2-vX.Y.Z.apk` and the `APP_VERSION` define, both set by the workflow. Local builds have no `APP_VERSION` and never offer an update.

Signing reads `android/key.properties` (gitignored), which the workflow writes from four repository secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD`. Without that file the release build falls back to debug keys so `flutter run --release` keeps working locally.

Generate the keystore once and keep an offline backup. Losing it means no further in-place updates are possible for installed users:

```bash
keytool -genkeypair -v -keystore ~/uthme2-release.jks \
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias uthme2
base64 -w 0 ~/uthme2-release.jks   # value for KEYSTORE_BASE64
```

Avoid backslashes in the passwords: they are written into a Java properties file, where `\` is an escape character.

## Disclaimer

This is a student built project. It is not affiliated with, endorsed by, or operated by the University of Thessaly.
