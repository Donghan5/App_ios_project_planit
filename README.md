# PlanIT

A schedule planner prototype. The repository contains two versions of the app: the original in SwiftUI and a port in Flutter. Both have a Korean interface.

> **In progress.** See [MILESTONES.md](MILESTONES.md) for the plan of the SwiftUI version.

## Features

| Feature | SwiftUI | Flutter |
|---|---|---|
| Create, edit and delete items | Yes | Yes |
| List grouped by date | Yes | Yes |
| Local storage | Core Data | SQLite |
| Mark as done | No | Yes, by swiping |
| Undo after a swipe | No | Yes |
| Duration | No | Yes |

## SwiftUI version

Requires Xcode 16 or later. The deployment target is iOS 18.0.

Open `PlanITself/PlanITself.xcodeproj` in Xcode and run it on a simulator or a device.

## Flutter version

Requires a Flutter version with Dart 3.7 or later. It uses Riverpod for state, go_router for navigation and sqflite for storage.

The platform folders are not in the repository, so generate them first:

```bash
cd planit_flutter
flutter create --platforms=ios,android .
flutter pub get
flutter run
```

`flutter test` runs the tests. They need no device.

## Limitations

- Only the Flutter version has automated tests. The Xcode test targets are still templates.
- The two versions store their data separately and do not have the same features.
