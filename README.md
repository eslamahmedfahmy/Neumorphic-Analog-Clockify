# Neumorphic TimeKit

An alarm, analog clock and stopwatch app with a neumorphic design, built with Flutter.

## Features

- Alarm system with custom audio
- Analog clock with neumorphic styling
- Stopwatch
- Splash screen and bottom navigation
- Alarms stored locally with SQLite

## Screenshots

Taken from a release web build in headless Chrome at phone size (390 x 844). Web has no SQLite and no alarm support, so the alarm list is empty here. The alarm itself was not run on a device.

| Alarm | Time | Stopwatch | Stopwatch running |
| --- | --- | --- | --- |
| <img src="docs/screenshots/alarm.png" width="170"> | <img src="docs/screenshots/time.png" width="170"> | <img src="docs/screenshots/stopwatch.png" width="170"> | <img src="docs/screenshots/stopwatch_running.png" width="170"> |

## Tech stack

| Area | Technology |
| --- | --- |
| Framework | Flutter, Dart |
| State management | Bloc (MVVM-style `view` / `view_model` / `model`) |
| UI | flutter_neumorphic, analog_clock, google_nav_bar, flutter_svg |
| Storage | sqflite, path_provider |
| Alarms | alarm package, permission_handler |

## Project structure

```
lib/
├── model/
├── res/
├── services/
├── view/        # alarm, clock, stopwatch, home, splash
└── view_model/
```

## Getting started

```bash
git clone https://github.com/eslamahmedfahmy/Neumorphic-Analog-Clockify.git
cd Neumorphic-Analog-Clockify
flutter pub get
flutter run
```

## Tests and CI

`flutter test` runs unit tests for the stopwatch, the time cubit and the alarm model, and a widget test for the splash screen. GitHub Actions runs analyze, tests and a debug APK build on every push and pull request.

## Known limits

- The "Time" and "World" tabs show the same clock screen, and the city cards (New York, Islamabad) and their offsets are hardcoded, not real time zone data.
- The alarm flow was not tested on a real Android or iOS device, only built in CI.
- The alarm list is stored with SQLite in app storage. Older installs that used a different storage path are not migrated.
- Web builds run, but alarms and SQLite do not work there.
- The app uses `alarm` 5.x (the old 1.2.x had no Android namespace and broke the build). On Android the app asks for the notification (Android 13+) and exact-alarm (Android 12+) permissions when you add an alarm; if you refuse, no alarm is set. Not tested on a device or emulator.

## License

MIT, see [LICENSE](LICENSE).

## Author

**Eslam Fahmy** · [LinkedIn](https://www.linkedin.com/in/eslam-ahmed-fahmy-340220202)
