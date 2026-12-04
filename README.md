# Netflux

A personal media library and player with a Netflix / Prime Video-style
experience. Browse your own downloaded movies and TV shows, track watch
progress, and sync it across devices.

M0 is the app shell only: navigation, design system, and demo content.
M1 adds the local library: Drift database, TMDB metadata, filename
parsing, and file import with automatic TMDB matching. Playback and sync
arrive in later milestones.

## Status

- M0 — App shell, design system, demo rows, working My List state
- M1 — Local library: Drift database, TMDB client, filename parser,
  file/folder import with TMDB matching and manual match (done)
- M2 — Player: media_kit, audio/subtitle tracks, speed, resume, PiP
- M3 — Progress and discovery: Continue Watching, history, watchlist
- M4 — Android TV layouts and D-pad navigation (done): TV detection via
  a MethodChannel to Android UiModeManager, 10-foot leanback home with a
  left nav rail, large poster cards with a scale-up + accent-border focus
  state, D-pad navigation everywhere including the player (left/right
  seeks ∓10s, center toggles play-pause, up/down shows controls), and a
  leanback launcher entry so the same APK shows on the TV home screen.
  The phone UI is unchanged when not on TV. Preview the TV layout on a
  phone with `--dart-define FORCE_TV_UI=true` (a preview aid, not a
  feature). M4 tests: TV detection with a fake method channel, D-pad
  focus traversal through the shell and rows, and TV player key handling.
- M5 — Sync: Firebase Auth + Firestore (done — code-complete, config-gated:
  see "Enable sync" below)
- M6 — Desktop and iOS polish (done): keyboard shortcuts, desktop-adaptive
  layouts with a nav rail and capped content width, hover/focus states on
  poster cards, and a cross-platform hygiene audit. iOS/macOS/Windows
  builds were not run in this sandbox (no Mac/Windows machine, no Linux
  toolchain) — see "Desktop" below.

## Tech stack

- Flutter 3.50.1 (latest stable)
- flutter_riverpod 3.5.0 for state management
- Clean architecture: `lib/core` + `lib/features`, one use case per file
- Playback (M2): media_kit
- Local database (M1): Drift (SQLite)
- Metadata (M1): TMDB API
- Sync (M5): Firebase Auth + Firestore

## Folder structure

```
lib/
  main.dart
  app.dart
  core/
    constants/      demo data (M0 only, replaced by real data in M1)
    providers/      Riverpod providers for shell state
    theme/          design tokens: colors, text styles, spacing, ThemeData
    widgets/        reusable UI: poster card, content row, hero banner,
                    section header, empty state, title details sheet
  features/
    home/           presentation/pages/home_page.dart
    search/         presentation/pages/search_page.dart
    downloads/      presentation/pages/downloads_page.dart
    mylist/         presentation/pages/mylist_page.dart
    library/        domain (entities, repositories, usecases, filename
                    parser), data (TMDB client, Drift database,
                    repository impl), presentation (providers, import
                    flow, manual match dialog)
    tv/             presentation/pages (TvShell, home, search, downloads,
                    my list, history, details) and widgets (TvFocusable,
                    TvPosterCard, TvContentRow) — 10-foot UI, D-pad only
    playback/       presentation/widgets/tv_player_keys.dart — D-pad key
                    resolution for the player
```

TV detection lives in `lib/core/device/tv_detection.dart`: a
`MethodChannel` (`netflux/tv`, `isTelevision`) backed by Android
`UiModeManager`, with a 2-second timeout so a silent platform never
blocks startup, plus the `--dart-define FORCE_TV_UI` preview override.
`AppShell` (`lib/app.dart`) switches between `TvShell` and `PhoneShell`
from `tvModeProvider`; the phone shell is untouched by TV mode.

Each feature follows clean architecture as it grows:

```
features/<name>/
  domain/
    entities/
    repositories/
    usecases/       one use case per file, pure Dart, no Flutter imports
  data/
    models/
    datasources/
    repositories/
  presentation/
    pages/
    widgets/
    providers/
```

Layer rules: presentation depends on domain, data implements domain
contracts, domain depends on nothing. No code comments anywhere in the
codebase by project convention.

## Design system

Netflix-dark tokens in `lib/core/theme/`:

- Background `#141414`, surface `#1F1F1F`, cards `#2A2A2A`
- Accent red `#E50914`
- Primary text white, secondary text `#B3B3B3`

Reusable widgets live in `lib/core/widgets/` and every screen is built
from them, so phone, TV, and desktop stay consistent.

## TMDB API key

The TMDB key is never committed to the repo. Pass it at build time:

```sh
flutter build apk --release --dart-define TMDB_API_KEY=<your key>
```

The app reads it with `const String.fromEnvironment('TMDB_API_KEY')`.
Without a key the app falls back to the built-in demo titles, so it
always runs. With a key, Home shows live TMDB trending, Search queries
TMDB, and file import auto-matches filenames to TMDB titles. TMDB
requests are cached in memory for 10 minutes and kept modest to stay
under the 40 requests / 10 seconds limit.

## Enable sync (M5)

Sync is off by default and the app runs exactly as before (local-only
Drift) until you enable it. No Firebase project exists yet and no
`google-services.json` is in the repo. To turn sync on:

1. Create a Firebase project at console.firebase.google.com (any name).
2. In the project, enable Authentication → Sign-in method → Google,
   and create a Firestore database in Native mode (production mode is
   fine; add rules that only let a signed-in user read/write their own
   `users/{uid}` documents).
3. Register the Android app in the project with package name
   `com.rafixox.netflux`, download `google-services.json`, and place it
   in `android/app/` (never commit it — it is git-ignored).
4. In `android/settings.gradle.kts`, add the Google services plugin to
   the plugins block:
   `id("com.google.gms.google-services") version "4.4.2" apply false`
   and in `android/app/build.gradle.kts` add
   `id("com.google.gms.google-services")` to the plugins block.
5. Rebuild with sync enabled, passing the Firebase web-app options from
   the project settings as dart-defines:

```sh
flutter build apk --release \
  --dart-define TMDB_API_KEY=<your key> \
  --dart-define NETFLUX_SYNC_ENABLED=true \
  --dart-define FIREBASE_API_KEY=<web api key> \
  --dart-define FIREBASE_APP_ID=<web app id> \
  --dart-define FIREBASE_MESSAGING_SENDER_ID=<sender id> \
  --dart-define FIREBASE_PROJECT_ID=<project id>
```

Then sign in from Downloads → the person icon → Account. Sync pushes
local progress, watchlist, and playback preferences to Firestore under
`users/{uid}/sync/` and pulls remote changes on sign-in and on app
start; conflicts resolve last-write-wins on `updatedAt` per item.
Changes made offline are queued in a local `pending_sync_ops` table
and uploaded when the network returns, so no local write is lost.
Without the dart-defines in step 5 the account screen shows
"Sync is off" and the app stays local-only.

## Desktop and keyboard shortcuts (M6)

Desktop (Windows/macOS/Linux) and iOS share the same codebase. Wide
screens (≥840px) get a left nav rail instead of the bottom bar, content
capped at 1024px (1280px at ≥1200px), more poster columns (6 at ≥840px,
8 at ≥1200px), larger posters and a taller hero. Poster cards show a
brightness + accent-border hover state, and keyboard focus is visible
(white outline on cards, accent focus color on buttons), so Tab
navigation works. The phone and TV layouts are unchanged.

Keyboard shortcuts (player, desktop and phone with a hardware
keyboard; none of them fire while typing in a text field):

| Key | Action |
| --- | --- |
| Space or K | Play / pause |
| J / L | Seek ∓10s |
| ← / → | Seek ∓5s |
| ↑ / ↓ | Volume up / down |
| M | Mute / unmute |
| F | Fullscreen (desktop, via `window_manager`) |
| , / . or [ / ] | Slower / faster playback |
| Esc | Exit fullscreen, otherwise close the player |
| Ctrl+K (Cmd+K on macOS) or / | Go to Search and focus the field |

Volume is persisted with the other playback preferences and syncs with
them when sync is on.

Platform notes, all verified by code audit (not by running the builds
here): `dart:io` file access and `file_picker` work on iOS, macOS,
Windows, and Linux as well as Android; the TV `MethodChannel` has a
2-second timeout and never blocks startup on other platforms; PiP is
guarded to Android; the Firebase plugins are inert while sync is off
(`Firebase.initializeApp` only runs with the M5 dart-defines). What was
not verified here: the iOS, macOS, and Windows builds need the user's
machines, and `flutter build linux` needs a Linux toolchain (clang++,
ninja, GTK dev libraries) that this sandbox does not have — the build
fails at CMake configuration for that reason, not because of the app
code. Fullscreen uses `window_manager` 0.5.0 (MethodChannel-based);
0.7.x was tried first and removed because its native build hook needs
GTK dev libraries, which broke `flutter test` in this sandbox.

## Build

```sh
export PATH="$HOME/workspace/flutter/bin:$PATH"
export JAVA_HOME="$HOME/workspace/android-sdk/jdk-17"
export ANDROID_HOME="$HOME/workspace/android-sdk"
export JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true"
export GRADLE_USER_HOME="$HOME/workspace/.gradle"
gradle --stop
flutter build apk --release
```

The sandbox Gradle setup needs the local Maven mirror
(`~/workspace/maven-mirror/mirror.py` on 127.0.0.1:18089) and the init
script in the Gradle home. If a VM replacement wiped it, run
`~/workspace/gradle-env/restore.sh` first.

## Tests

```sh
flutter analyze
flutter test
```
