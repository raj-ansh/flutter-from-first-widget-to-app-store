# Flutter: From First Widget to App Store — Companion Code

The complete example code for the book **Flutter: From First Widget to App Store** —
*A Practical Guide to iOS and Android Development with Dart 3* by Rajkumar Panda.

Every listing in the book comes from this project. The Dart and Kotlin code is
compiled and tested; the exceptions are the gRPC client in Chapter 16 (shown for
illustration) and the Swift code in Chapter 18, which follows the Flutter iOS
template but has not been built on a Mac.
The project is called `fcr_code`. Each chapter's code lives in its own folder.

## Requirements

- Flutter 3.47 or later (the code is verified with Flutter 3.47.6 and Dart 3.13.5)
- For Android: Android Studio or the Android SDK command-line tools
- For iOS and macOS: a Mac with Xcode

Check your setup with `flutter doctor` (Chapter 1).

### Flutter 3.50

Flutter 3.50 was released after this code was verified. The Android build already uses the
versions Flutter 3.50 requires (Android Gradle Plugin 9.1.1, Gradle 9.3.1, Kotlin Gradle Plugin
2.4.10). Flutter 3.50 also deprecates the built-in Material and Cupertino libraries in favor of
the `material_ui` and `cupertino_ui` packages; the code still uses the built-in imports, which
Flutter 3.50 reports as deprecated but still builds. Section A.8 of the book explains how to
migrate.

## Getting started

```bash
git clone https://github.com/raj-ansh/flutter-from-first-widget-to-app-store.git
cd flutter-from-first-widget-to-app-store
flutter pub get
flutter run
```

The app opens an **example browser** that lists the runnable examples by chapter.

## Project layout

| Folder | Contents |
|---|---|
| `lib/chNN/` | The examples of chapter NN |
| `lib/catalog.dart` | The list of examples shown by the example browser |
| `bin/` | Command-line Dart programs (Chapters 3–5): `dart run bin/ch03_basics.dart` |
| `test/` | Unit and widget tests, one file or more per chapter |
| `test/goldens/` | Golden tests with their approved images (Chapter 20) |
| `integration_test/` | Integration tests that run the app on a device or emulator (Chapter 20) |
| `test/leaks/` | Widget tests with leak tracking turned on (Chapter 21) |
| `test_driver/perf_driver.dart` | Saves the frame timings of `integration_test/scroll_performance_test.dart` (Chapter 21) |
| `tool/coverage_summary.dart` | Prints line coverage per file after `flutter test --coverage` |
| `tool/perf_summary.dart` | Prints the frame timings that `perf_driver.dart` saved |
| `tool/check_permissions.dart` | Fails when a merged Android manifest asks for a permission that is not approved (Chapter 22) |
| `config/` | Settings for each environment, used with `--dart-define-from-file` (Chapter 22) |
| `assets/icon/` | The app icon; `dart run flutter_launcher_icons` generates the platform icons from it |
| `.github/` | The GitHub Actions workflow and Dependabot settings (Chapter 22) |
| `tool/api_server.dart` | The local shop server used in Chapter 16 |
| `tool/sitecheck_server.dart` | The SiteCheck server used in Chapter 23 (password `inspect`) |
| `tool/sitecheck_l10n/` | Settings for generating SiteCheck's messages: `cd tool/sitecheck_l10n && flutter gen-l10n` |
| `tool/screenshots/` | Golden tests that produce the book's screenshots |
| `protos/` | The gRPC service description from Chapter 16 (not compiled) |
| `pigeons/` | Pigeon input for Chapter 18: `dart run pigeon --input pigeons/device_api.dart` |
| `android/app/src/main/kotlin/` | Chapter 18's method channel, event channel and Pigeon host API in Kotlin |
| `ios/Runner/AppDelegate.swift` | The same native code in Swift |
| `lib/l10n/`, `l10n.yaml` | Chapter 19's translations (ARB files in English, Spanish and Arabic) and the code `flutter gen-l10n` generates from them; `flutter pub get` regenerates it |
| `assets/` | Images, data and the Archivo font (SIL Open Font License, see `assets/fonts/OFL-Archivo.txt`) |

## Running the tests

```bash
flutter analyze
flutter test                          # unit, widget and golden tests
flutter test --exclude-tags golden    # on systems where the goldens were not made
```

The golden images in `test/goldens` were made on Windows. If they fail on another
system only by a few pixels, exclude the `golden` tag or regenerate them with
`flutter test --update-goldens test/goldens` and review the images.

Integration tests need a device, emulator or simulator:

```bash
flutter test integration_test/checkout_journey_test.dart -d <device-id>
flutter test integration_test/native_code_test.dart -d <device-id>
```

Performance tests run with `flutter drive`, in profile mode on a physical device. The driver
writes the timelines and summaries to `build/`:

```bash
flutter drive --profile --driver=test_driver/perf_driver.dart \
  --target=integration_test/scroll_performance_test.dart -d <device-id>
dart run tool/perf_summary.dart
```

## Release builds (Chapter 22)

```bash
flutter build appbundle --dart-define-from-file=config/prod.json \
  --obfuscate --split-debug-info=build/symbols
```

Release builds are signed with the key described in `android/key.properties` (never
committed). Without that file they are signed with the debug key: they install and run,
but Google Play rejects them. Chapter 22 shows how to create an upload key. The workflow
in `.github/workflows/ci.yml` runs the analyzer, the tests, the golden tests on Windows,
a release build and the integration tests on an Android emulator for every push, and checks
that the patches for Chapter 23's exercises still apply.

## The local server (Chapter 16)

The networking examples talk to a small server written with `dart:io`:

```bash
dart run tool/api_server.dart          # http://localhost:8080
```

- Desktop, web and the iOS Simulator reach it at `localhost`.
- On an Android emulator or a USB-connected phone, run `adb reverse tcp:8080 tcp:8080` first,
  or pass `--dart-define=API_URL=http://10.0.2.2:8080`.
- On a physical iPhone, pass your computer's address on the local network, for example
  `--dart-define=API_URL=http://192.168.1.20:8080`.

## SiteCheck (Chapter 23)

The capstone app lives in `lib/ch23`. It also runs from the example browser with a fake
server and a switch that turns the network off. To run it against real HTTP:

```bash
dart run tool/sitecheck_server.dart    # http://localhost:8080
flutter run -t lib/ch23/main_sitecheck.dart --dart-define-from-file=config/dev.json
```

Sign in with any email and the password `inspect`. The same `adb reverse` advice applies.

## Exercise solutions (Appendix E)

The solutions to the starred exercises are tested like the chapters' code. They leave the
chapters' code as the book prints it.

| Path | Contents |
|---|---|
| `lib/solutions/chNN_solutions.dart` | The Dart solutions for chapter NN |
| `test/solutions/` | Their tests: `flutter test test/solutions` |
| `lib/solutions/l10n/`, `tool/solutions_l10n/` | Messages for the Chapter 19 solutions, in four languages: `cd tool/solutions_l10n && flutter gen-l10n` |
| `assets/solutions/` | The logo in four resolutions (Exercise 12.1) |
| `solutions/ch18/` | Kotlin and Swift for Chapter 18's exercises; copy them into a new Flutter project |
| `solutions/ch22/` | The permission check that reads `approved_permissions.txt`: `dart run solutions/ch22/check_permissions.dart` |
| `solutions/ch23/` | Chapter 23's solutions, as patches against SiteCheck |
| `test_driver/budget_driver.dart` | The performance driver with a frame budget (Exercise 21.3) |
| `config/staging.json` | The staging settings (Exercise 22.1) |

To try a Chapter 23 solution, apply its patch to a clean working tree, run the tests, and
restore the files afterwards:

```bash
git apply solutions/ch23/ex4_rejected_reports.patch
flutter test test/ch23_sitecheck_test.dart
git checkout -- lib test
```

## Chapters

| # | Chapter |
|---|---|
| 1 | How Flutter Works and Setting Up Your Machine |
| 2 | Your Daily Toolkit: CLI, Hot Reload, IDEs and DevTools |
| 3 | Dart Fundamentals |
| 4 | Object-Oriented and Modern Dart |
| 5 | Asynchronous Dart: Futures, Streams and Isolates |
| 6 | Thinking in Widgets |
| 7 | Mastering Layout |
| 8 | Forms and User Input |
| 9 | Lists, Grids, Scrolling and Page Structure |
| 10 | Navigation and Routing |
| 11 | Theming, Material 3 and Adaptive Design |
| 12 | Gestures, Assets and Custom Painting |
| 13 | Animations |
| 14 | State Management Fundamentals |
| 15 | App Architecture with Provider, Riverpod and Bloc |
| 16 | Networking and Data Formats |
| 17 | Local Persistence and Security |
| 18 | Platform Integration and Plugins |
| 19 | Internationalization and Accessibility |
| 20 | Testing Flutter Apps |
| 21 | Debugging and Performance |
| 22 | Building, Releasing and Maintaining Apps |
| 23 | Capstone: SiteCheck, a Field Inspection App |

## Reporting a problem

If an example does not work with your Flutter version, please open an issue with the output of
`flutter --version` and the error message.

## License

The code is released under the MIT License (see `LICENSE`). The Archivo font is under the
SIL Open Font License 1.1. The book's text is not part of this repository and remains
© 2026 Rajkumar Panda.

Flutter, Dart and Android are trademarks of Google LLC. Apple, iOS, macOS, Xcode and
App Store are trademarks of Apple Inc. This project is not affiliated with Google or Apple.
