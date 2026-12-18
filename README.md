# Field Log

A minimal offline-first Flutter app for logging shop visits. **Works without signal**: visits are saved on the device and show an explicit sync state (`pending`, `syncing`, `synced`, or `failed`).

## Features

- **Today's Visits:** Lists visits logged today with status badges, an AppBar **Simulate Offline / Fail** toggle, **Sync Now**, and a per-visit **Retry** action.
- **Log Visit:** Form with required shop name, an outcome selector, an optional note, and an optional shop-front photo.
- **Shop Photos:** Capture a photo with the camera. Photos are copied into app documents storage and stay linked to the visit across restarts.

## How Offline Sync Works

- `VisitDb` persists visits locally with `sqflite`, so they survive app restarts.
- Shop-front photos are copied into app documents storage and referenced from the visit row. Database version 3 adds the optional `photo_path` column while preserving existing visits.
- At startup, interrupted `syncing` rows are recovered by resetting them to `pending`.
- `FakeSyncClient` uses each visit's UUID as an idempotency key, so retrying a visit does not create duplicates.

## Tech Stack

- Flutter
- Runtime dependencies: `sqflite`, `path`, `uuid`, `image_picker`, `path_provider`, `material_ui`
- Development dependencies: `flutter_test`, `sqflite_common_ffi`, `flutter_lints`, `flutter_launcher_icons`

## Project Structure

```text
lib/
|-- main.dart
|-- models/
|-- data/
|-- state/
`-- ui/
test/
`-- sync_retry_test.dart
docs/
`-- field_log_demo.mp4
```

## Demo

<video controls width="640" src="./docs/field_log_demo.mp4">
  Your Markdown viewer does not support inline video.
</video>

[Open or download the Field Log screen recording](./docs/field_log_demo.mp4).

## Run and Test

```sh
flutter pub get
flutter run
flutter analyze
flutter test
```

## Manual Verification Checklist

1. Turn **Simulate Offline / Fail** on and log a visit.
2. Force-close and reopen the app; verify the visit persists.
3. Turn offline simulation off.
4. Tap **Retry** on the visit or **Sync Now**.
5. Confirm its status becomes `synced`.
6. Log another visit with **Take shop photo**; verify its photo appears on the visit after saving and reopening the app.
