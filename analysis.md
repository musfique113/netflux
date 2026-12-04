# Netflux — Local-First Personal Media Library Analysis & Specification

## 1. Repository Baseline & Environment

- **Branch**: `feat/local-media-library` (branched from `develop` at `0383608`)
- **Flutter**: `3.50.1` (stable) | **Dart**: `3.14.0`
- **Target Platforms**: Android, Android TV (`LEANBACK_LAUNCHER`), iOS, macOS, Windows, Linux, Web
- **State Management & DI**: `flutter_riverpod` (`^3.5.0`) — `Notifier`, `AsyncNotifier`, `FutureProvider`, `Provider`
- **Database**: `drift` (`^2.35.4`) + `drift_flutter` (`^0.3.1`), SQLite (`LibraryDatabase`, upgraded `schemaVersion = 4` → `5`)
- **Networking / Metadata**: `dio` (`^5.11.1`) against TMDB API v3 (`TmdbRemoteDataSource`), `cached_network_image` (`^4.1.1`)
- **Secure Storage**: `flutter_secure_storage` (`^11.2.0`) for user-supplied TMDB API key
- **Video Player**: `media_kit` (`^1.2.6`) + `media_kit_video` (`^2.0.1`) + `media_kit_libs_video` (`^1.0.7`), `floating` (`^6.0.0`) for Android PiP
- **File Picker**: `file_picker` (`^13.4.1`)

---

## 2. Final Implementation Status

### 1. Local Folder Access — Implemented
- **Interface & Gateway**: [`MediaSourceGateway`](lib/features/library/domain/services/media_source_gateway.dart) implemented by [`PlatformMediaSourceGateway`](lib/features/library/data/services/platform_media_source_gateway.dart) using `FilePicker.pickDirectory()`.
- **Android SAF**: [`MainActivity.kt`](android/app/src/main/kotlin/com/netflux/app/MainActivity.kt) exposes MethodChannel `netflux/media_source` (`takePersistablePermission`, `releasePersistablePermission`, `hasPersistedPermission`, `documentExists`, `listTreeFiles` via `DocumentsContract`). Only user-selected folders are accessed; no broad external storage permissions are requested.
- **macOS / iOS**: [`MainFlutterWindow.swift`](macos/Runner/MainFlutterWindow.swift), [`AppDelegate.swift`](ios/Runner/AppDelegate.swift), and macOS entitlements (`com.apple.security.files.user-selected.read-only`, `com.apple.security.files.bookmarks.app-scope` in `macos/Runner/*.entitlements`) persist and resolve security-scoped bookmarks.
- **UI & Recovery**: [`DownloadsPage`](lib/features/downloads/presentation/pages/downloads_page.dart) and [`TvDownloadsPage`](lib/features/tv/presentation/pages/tv_downloads_page.dart) display Media Folders, permission status (`accessible`, `permissionDenied`, `missing`), `Rescan`, `Fix access` re-authorization, `Remove`, and platform background-scanning limitation notes.

### 2. Media Scanner and File Index — Implemented
- **Incremental Scanner**: [`MediaScannerService`](lib/features/library/data/services/media_scanner_service.dart) streams discovered files in batches, yields between chunks to keep UI responsive, extracts name, extension, size, modified time, parsed quality/resolution, and normalizes titles while preserving original display filenames.
- **Change & Duplicate Handling**: Enforces unique `file_path` index in Drift, detects new, modified, moved/relocated (by `fileName` + `sizeBytes` when old path is absent), deleted (`MediaFileStatus.missing`), and permission-revoked (`MediaFileStatus.inaccessible`) files. Overlapping folders never create duplicate rows.
- **Progress & Unmatched State**: Shows live scan counts, completion `ScanSummary`, actionable errors, and Unmatched / Needs Review filters in Downloads and [`LibraryBrowsePage`](lib/features/library/presentation/pages/library_browse_page.dart).

### 3. Movie and TV Episode Recognition — Implemented
- **Parser**: [`filename_parser.dart`](lib/features/library/domain/utils/filename_parser.dart) (`parseFilename`, `parseMediaPath`) parses movies + optional years, `S01E02`, `S01E01E02`, `S01E01-E02`, `1x02`, `Season X Episode Y`, parent season folders (`Show/Season 01/02 - Title.mkv`, `Show/S02/E05.mp4`), multi-part markers (`Part 1`, `CD1`), resolution/release tags, and classifies files as `movie`, `episode`, or `unknown` with confidence & ambiguity flags.
- **Known Limitations**:
  - Absolute anime episode numbering without season markers (e.g., `Show - 104.mkv`) and `102`-style 3-digit compact season+episode codes are intentionally not auto-split to avoid false positives on movies like `2046` or `300`.
  - Embedded container duration/resolution probing (via `ffprobe`) is not run during folder scans to keep scanning fast on thousands of files; resolution/quality is parsed from filenames and duration is captured on playback.

### 4. TMDB Metadata Integration — Implemented
- **Client & Caching**: [`TmdbRemoteDataSource`](lib/features/library/data/datasources/tmdb_remote_datasource.dart) adds year/media-type search hints, HTTP 429 retry-after backoff, `voteCount`, full `releaseDate`, `status`, `/movie/upcoming`, and `tvNextEpisodeToAir`.
- **Offline Persistence**: `Titles`, `TvSeasons`, and `TvEpisodes` tables persist details, cast, seasons, and episodes in SQLite (`LibraryDatabase`), with `titleDetailsProvider`, `tvSeasonsProvider`, and `seasonEpisodesProvider` falling back to cached DB data when offline.
- **Privacy & Attribution**: Only title queries are sent to TMDB; local file paths and video content never leave the device. TMDB attribution is displayed in [`AccountPage`](lib/features/sync/presentation/pages/account_page.dart).

### 5. Match Review and Manual Corrections — Implemented
- **Confidence Scoring**: [`MatchEvaluator`](lib/features/library/domain/utils/match_evaluator.dart) scores title similarity, year proximity, media type, and ambiguity signals; only matches `>= 0.75` auto-accept (`MatchStatus.autoMatched`), while uncertain matches route to `MatchStatus.needsReview` or `MatchStatus.unmatched`.
- **Manual Correction & Lock**: [`ManualMatchDialog`](lib/features/library/presentation/widgets/manual_match_dialog.dart) searches TMDB and local library titles, allows editing TV Season/Episode numbers or unlinking a match, and sets `isManualMatch = true` so rescans never overwrite confirmed manual assignments.

### 6. Data Model and Persistence — Implemented
- **Schema v5**: [`library_local_datasource.dart`](lib/features/library/data/datasources/library_local_datasource.dart) adds `Profiles`, `MediaSources`, `TvSeasons`, `TvEpisodes`, `WatchHistoryRows`, `PersonalRatings`, extends `Titles` & `MediaFiles`, scopes `PlaybackProgressRows` and `WatchlistRows` by `profileId`, adds unique indexes, and migrates v4 databases safely into Profile `1` ("Default").
- **Preservation Guarantee**: Deleting or missing local files does not delete `Titles`, `PersonalRatings`, or `WatchHistoryRows`. No image binaries are stored in SQLite.

### 7. Library Screens and Navigation — Implemented
- **Browse & Home**: [`HomePage`](lib/features/home/presentation/pages/home_page.dart) and [`TvHomePage`](lib/features/tv/presentation/pages/tv_home_page.dart) feature local hero carousel, `Continue Watching`, `Recently Added`, `Movies`, `TV Shows`, `Recently Watched`, `Because you watched`, `Upcoming Releases & Episodes`, and `My List`, plus [`LibraryBrowsePage`](lib/features/library/presentation/pages/library_browse_page.dart) (Movies / TV Shows / Unmatched tabs, genre & on-device filters, sorting).
- **Details & Search**: [`TitleDetailsSheet`](lib/core/widgets/title_details_sheet.dart) and [`TvDetailsPage`](lib/features/tv/presentation/pages/tv_details_page.dart) show TMDB community rating + vote count, local personal rating, tap-to-play episodes, clear separation between on-device vs metadata-only episodes, multi-version file list, mark watched/unwatched, and fix match. [`SearchPage`](lib/features/search/presentation/pages/search_page.dart) & [`TvSearchPage`](lib/features/tv/presentation/pages/tv_search_page.dart) search local titles, cached episode titles, and TMDB.

### 8. Local Playback and Resume — Implemented
- **Player & Resume**: [`MediaKitPlayerService`](lib/features/playback/data/services/media_kit_player_service.dart) fixes `content://` URI playback on Android, checks local file existence before opening, and preserves sidecar/audio/subtitle/speed/PiP support.
- **Lifecycle, Anti-Scrub & Controls**: [`PlayerNotifier`](lib/features/playback/presentation/providers/player_providers.dart) and [`PlayerPage`](lib/features/playback/presentation/pages/player_page.dart) flush progress on pause, close, and `AppLifecycleListener` background/detach events, skip redundant DB writes when unchanged, accumulate real watched duration (`PlaybackMath.canAutoComplete`) so instant scrubbing to the end does not falsely mark watched, and provide manual mark-watched/unwatched (`markFileWatchedState`).

### 9. Profiles, Ratings, and Watchlist — Implemented
- **Multi-Profile & Ratings**: [`ProfileSwitcherCard`](lib/features/profiles/presentation/widgets/profile_switcher_card.dart) and [`PersonalRatingSection`](lib/features/profiles/presentation/widgets/personal_rating_section.dart) manage local profiles and 1–5 star local ratings clearly distinguished from TMDB community ratings. Switching profiles refreshes all profile-scoped providers (`playbackRepositoryProvider`, `watchlistRepositoryProvider`, `continueWatchingProvider`, `playbackHistoryProvider`, `titlePersonalRatingProvider`).

### 10. Upcoming Releases and Episodes — Implemented
- **Upcoming Schedule**: `upcomingMediaProvider` prioritizes `next_episode_to_air` (and cached future episodes when offline) for TV shows already in the local library, followed by `/movie/upcoming`. [`UpcomingRow`](lib/core/widgets/upcoming_row.dart) labels items clearly as non-playable TMDB release info and formats dates via [`formatUpcomingDate`](lib/core/utils/date_format.dart) (`Date unknown` when null/invalid).

---

## 3. TMDB & Platform Setup Notes

- **TMDB API Key**: Pass `--dart-define TMDB_API_KEY=<key>` at build/run time or enter a v3 API key in **Profile & Settings** (stored locally via `flutter_secure_storage`, excluded from cloud sync and Android backup).
- **Android / Android TV**: Uses Storage Access Framework (`pickDirectory` + `takePersistableUriPermission`) with no `READ_EXTERNAL_STORAGE` / `MANAGE_EXTERNAL_STORAGE` permission needed.
- **macOS / iOS**: Requires `com.apple.security.files.user-selected.read-only` and `com.apple.security.files.bookmarks.app-scope` entitlements (configured in `macos/Runner/*.entitlements`).
- **Background Scanning**: Restricted by Android SAF and Apple sandboxing; Netflux scans when folders are added or when the user taps **Rescan** / **Rescan all**.
