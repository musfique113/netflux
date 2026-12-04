<p align="center">
  <img src="docs/branding/logo.svg" alt="Netflux logo" width="600">
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter 3.50"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart" alt="Dart"></a>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Android%20TV%20%7C%20iOS%20%7C%20macOS%20%7C%20Windows-141414" alt="Platforms">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-E50914" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/PRs-welcome-E50914" alt="PRs welcome">
</p>

<p align="center"><strong>Your movies. Your TV. Your library.</strong></p>

Netflux is a personal media library and player with a Netflix / Prime Video-style
experience. It plays **your own downloaded movies and TV shows** — no streaming
service, no DRM, no account required. TMDB supplies posters, backdrops, cast,
and synopses; everything else lives on your device.

- **Library** — import files or whole folders; filenames are parsed and
  auto-matched to TMDB titles, with manual matching when the guess is wrong.
- **Player** — media_kit playback with audio/subtitle track switching
  (including `.srt` / `.vtt` / `.ass` sidecars), 0.5–2x speed, subtitle
  styling, fit modes, and picture-in-picture on Android.
- **Progress** — resume exactly where you left off, per movie and per
  episode; Continue Watching and playback history; watched indicators.
- **Discovery** — watchlist, "Because you watched" genre recommendations,
  and full-text search across TMDB.
- **Android TV** — a 10-foot leanback UI with D-pad navigation everywhere,
  including the player (left/right seeks ∓10s, center toggles play/pause).
- **Sync (optional)** — Firebase Auth + Firestore syncs progress, watchlist,
  and preferences across devices. Off by default; local-first with an
  offline queue, last-write-wins per item.
- **Desktop** — keyboard shortcuts, adaptive layouts with a nav rail on wide
  screens, hover and focus states.

## Screenshots

<table>
  <tr>
    <td><img src="docs/screenshots/home.png" alt="Home" width="250"></td>
    <td><img src="docs/screenshots/details.png" alt="Title details" width="250"></td>
    <td><img src="docs/screenshots/search.png" alt="Search" width="250"></td>
  </tr>
  <tr>
    <td align="center">Home</td>
    <td align="center">Title details</td>
    <td align="center">Search</td>
  </tr>
</table>

<table>
  <tr>
    <td><img src="docs/screenshots/tv_home.png" alt="Android TV home"></td>
  </tr>
  <tr>
    <td align="center">Android TV — leanback home</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/tv_details.png" alt="Android TV details"></td>
  </tr>
  <tr>
    <td align="center">Android TV — title details</td>
  </tr>
</table>

Screenshots are rendered from the real app by `test/screenshot_test.dart`
(golden tests with real fonts and real TMDB poster art), so they stay
in sync with the UI — run `flutter test --update-goldens
test/screenshot_test.dart` to regenerate them.

## Getting started

### Prerequisites

- Flutter 3.50+ (latest stable)
- Android SDK (API 34+) for Android builds, or Xcode for iOS
- A free [TMDB API key](https://www.themoviedb.org/settings/api) (v3 auth)

### Run

```sh
git clone https://github.com/rafixox/netflux.git
cd netflux
flutter pub get
flutter run --dart-define TMDB_API_KEY=<your key>
```

You can also run `flutter run` without a build-time key, then open the profile
icon on Home (or Downloads → Profile & settings) and enter your **TMDB API key
(v3)** under Movie artwork & metadata. On TV, use Downloads → Profile & settings.
The app validates the key before saving it in device secure storage and refreshes
the catalog automatically. No account or rebuild is required. The saved key
takes priority over a build-time key, stays on this device, and is excluded from
account sync and Android backups. Remove it from the same form to return to the
build-time key, or demo mode if there is none.

Build-time keys remain supported through `String.fromEnvironment('TMDB_API_KEY')`.
Without a key the app falls back to built-in demo titles with placeholder artwork,
so it always runs. With a key, Home shows live
TMDB trending, Search queries TMDB, and file import auto-matches filenames.
TMDB requests are cached in memory for 10 minutes.

### Build the Android APK

```sh
flutter build apk --release --dart-define TMDB_API_KEY=<your key>
```

The APK is at `build/app/outputs/flutter-apk/app-release.apk`. It is signed
with the debug key, so install it by sideloading (allow install from unknown
sources). The same APK also appears on the Android TV home screen thanks to
the leanback launcher entry.

Preview the TV layout on a phone with:

```sh
flutter run --dart-define FORCE_TV_UI=true --dart-define TMDB_API_KEY=<your key>
```

## Sync (optional)

Sync is off by default and the app runs fully local-only (Drift/SQLite)
until you enable it. To turn it on:

1. Create a Firebase project at
   [console.firebase.google.com](https://console.firebase.google.com).
2. Enable Authentication → Sign-in method → Google, and create a Firestore
   database in Native mode. Add rules so a signed-in user can only
   read/write their own `users/{uid}` documents.
3. Register the Android app with package name `com.netflux.app`,
   download `google-services.json`, and place it in `android/app/`
   (never commit it — it is git-ignored).
4. Add the Google services plugin: `id("com.google.gms.google-services")
   version "4.4.2" apply false` in `android/settings.gradle.kts`, and
   `id("com.google.gms.google-services")` in `android/app/build.gradle.kts`.
5. Rebuild with sync enabled, passing the Firebase web-app options from the
   project settings as dart-defines:

```sh
flutter build apk --release \
  --dart-define TMDB_API_KEY=<your key> \
  --dart-define NETFLUX_SYNC_ENABLED=true \
  --dart-define FIREBASE_API_KEY=<web api key> \
  --dart-define FIREBASE_APP_ID=<web app id> \
  --dart-define FIREBASE_MESSAGING_SENDER_ID=<sender id> \
  --dart-define FIREBASE_PROJECT_ID=<project id>
```

Then sign in from Downloads → the person icon → Account. Sync pushes local
progress, watchlist, and preferences to Firestore under
`users/{uid}/sync/` and pulls remote changes on sign-in and app start;
conflicts resolve last-write-wins on `updatedAt` per item. Changes made
offline queue in a local `pending_sync_ops` table and upload when the
network returns, so no local write is lost.

## Keyboard shortcuts

On desktop, and on phones with a hardware keyboard. Shortcuts never fire
while typing in a text field.

| Key | Action |
| --- | --- |
| Space or K | Play / pause |
| J / L | Seek ∓10s |
| ← / → | Seek ∓5s |
| ↑ / ↓ | Volume up / down |
| M | Mute / unmute |
| F | Fullscreen (desktop) |
| , / . or [ / ] | Slower / faster playback |
| Esc | Exit fullscreen, otherwise close the player |
| Ctrl+K (Cmd+K on macOS) or / | Go to Search and focus the field |

## Architecture

Clean architecture with Riverpod, one use case per file, no code comments
by project convention.

```
lib/
  main.dart            entry point
  app.dart             AppShell — switches phone / TV / desktop shells
  core/
    theme/             design tokens: colors, text styles, spacing
    device/            TV detection, desktop window helpers
    layout/            responsive breakpoints
    widgets/           poster card, content row, hero banner, empty state
  features/
    library/           TMDB client, Drift database, filename parser,
                       file/folder import with auto + manual match
    playback/          media_kit player service, resume, PiP
    watchlist/         persisted watchlist
    history/           playback history, recently watched
    recommendations/   "Because you watched" (TMDB discover)
    tv/                10-foot UI: shell, home, details, search,
                       downloads, my list, history, focus widgets
    sync/              Firebase Auth + Firestore sync engine,
                       offline queue, last-write-wins merge
```

Layer rules: presentation depends on domain, data implements domain
contracts, domain depends on nothing.

Design system (Netflix-dark, in `lib/core/theme/`): background `#141414`,
surface `#1F1F1F`, cards `#2A2A2A`, accent red `#E50914`, primary text white,
secondary text `#B3B3B3`.

## Tech stack

- Flutter 3.50 + Riverpod 3.5
- Playback: [media_kit](https://github.com/media-kit/media-kit) (libmpv)
- Local database: [Drift](https://drift.simonbinder.eu/) (SQLite)
- Metadata: [TMDB API](https://www.themoviedb.org/documentation/api)
- Sync: Firebase Auth + Cloud Firestore, Google Sign-In

## Tests

```sh
flutter analyze
flutter test
```

140+ unit and widget tests. Note: the full `flutter test` run can stall
under memory pressure on small machines — run test files separately in
that case (`flutter test test/screenshot_test.dart`, etc.).

## Application identity

The application identifier is `com.netflux.app`: Android package and namespace,
iOS/macOS bundle ID, Linux application ID, Windows AppUserModelID, and web manifest
ID. The Dart package name remains `netflux`.

This identity installs separately from older builds. Existing local libraries,
preferences, and saved keys stay with the old installation; they are not deleted
or automatically copied. If optional Firebase sync is configured, register the
new Android/iOS/macOS app IDs and replace the corresponding Firebase configuration
before building a sync-enabled release.

## Platform notes

- **Android / Android TV** — fully supported; the same APK serves both.
  TV detection uses a MethodChannel to Android `UiModeManager` with a
  2-second timeout so a silent platform never blocks startup.
- **iOS / macOS / Windows** — same codebase, same features. These builds
  were not run in CI here (they need a Mac/Windows machine); the code is
  audited for cross-platform issues (no Android-only imports in shared
  code, PiP guarded to Android, TV channel timeout-guarded).
- **Linux** — needs a desktop toolchain (clang++, ninja, GTK dev
  libraries) that this sandbox does not have; `flutter build linux`
  fails at CMake configuration for that reason, not because of app code.
- **Casting** — not supported; there is no reliable Flutter Chromecast
  path.

## Contributing

Contributions are welcome. Please:

1. Fork the repo and create a branch from `main`.
2. Keep the architecture rules above (clean architecture, Riverpod, one
   use case per file, no code comments).
3. Add or update tests for behavior changes; keep `flutter analyze`
   clean.
4. Open a pull request with a clear description and, for UI changes, a
   screenshot.

## License

MIT — see [LICENSE](LICENSE). This project is not affiliated with
Netflix, TMDB, or Google. Movie and TV metadata and artwork come from
[TMDB](https://www.themoviedb.org/) under their terms of use.
