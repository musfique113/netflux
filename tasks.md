# Tasks: Local-First Personal Media Library

## Progress Summary

- Audit: Completed
- Folder access and scanning: Completed
- Filename recognition: Completed
- TMDB integration and matching: Completed
- Library UI: Completed
- Playback and progress: Completed
- Profiles, ratings, and watchlist: Completed
- Upcoming content: Completed
- Tests and platform verification: Completed

---

## 0. Repository Audit and Baseline

- [x] Read `analysis.md` and inspect the complete Flutter repository.
- [x] Identify Flutter/Dart versions, target platforms, dependencies, and build commands.
- [x] Map app architecture: routing, state management, dependency injection, feature modules, and design system.
- [x] Inspect existing database, entities, repositories, migrations, and persistence conventions.
- [x] Inspect current video player and supported local playback formats.
- [x] Inspect folder/file access, permissions, and platform-specific code for Android and iOS.
- [x] Inspect TMDB client, API configuration, models, caching, and image handling.
- [x] Inspect existing account/profile, rating, watchlist, history, and settings functionality.
- [x] Run baseline formatter checks, static analysis, tests, and supported builds where practical.
- [x] Record each requirement's current status with relevant file paths in `analysis.md`.
- [x] Create an implementation plan based on the actual codebase and dependencies.

## 1. Local Folder Access

- [x] Define a platform-independent media-source interface.
- [x] Implement folder selection using supported platform APIs.
- [x] Persist folder access correctly where the platform supports it.
- [x] Handle Android Storage Access Framework/content URI behavior.
- [x] Handle iOS document-picker/security-scoped access behavior, if iOS is supported.
- [x] Store a durable platform file reference; do not assume temporary URIs are permanent paths.
- [x] Add permission status and permission-recovery handling.
- [x] Add UI to add, view, and remove media folders.
- [x] Clearly explain platform limitations, including background scanning restrictions.

## 2. Media Scanner and File Index

- [x] Discover supported video files recursively within selected sources.
- [x] Extract file name, extension, size, modification time, and available duration/resolution metadata.
- [x] Normalize filenames for matching while preserving the original display name.
- [x] Detect new, changed, removed, renamed, and inaccessible files.
- [x] Prevent duplicate records across repeated scans or overlapping sources.
- [x] Support incremental rescanning.
- [x] Run scanning asynchronously without blocking the UI.
- [x] Show scan progress, completion summary, and actionable errors.
- [x] Add an Unmatched Media state for files that cannot be confidently classified.
- [x] Handle large libraries without loading every file into memory at once.

## 3. Movie and TV Episode Recognition

- [x] Implement filename parsing for movie titles and optional years.
- [x] Implement TV parsing for `S01E02`, `1x02`, season folders, and common variations.
- [x] Support punctuation, release tags, resolution tags, and common filename noise.
- [x] Classify files as movie, episode, or unknown.
- [x] Handle ambiguous names without silently choosing an unreliable match.
- [x] Add unit tests for representative filenames and edge cases.
- [x] Document unsupported naming patterns and any parser limitations.

## 4. TMDB Metadata Integration

- [x] Reuse or improve the existing TMDB client instead of creating a duplicate.
- [x] Verify secure API-key configuration; do not commit secrets.
- [x] Search TMDB using title, year, and media type.
- [x] Retrieve movie and TV details, artwork, genres, dates, runtime, ratings, and vote counts when available.
- [x] Retrieve TV seasons and episode metadata.
- [x] Cache metadata and avoid unnecessary repeat requests.
- [x] Handle rate limits, network failures, missing fields, and offline mode.
- [x] Respect TMDB API and attribution requirements.
- [x] Never send local video files or full local paths to TMDB.

## 5. Match Review and Manual Corrections

- [x] Implement a match-confidence strategy using available title/year/type/episode signals.
- [x] Automatically accept only sufficiently confident matches.
- [x] Provide a manual TMDB search and selection flow for uncertain matches.
- [x] Allow users to correct movie, show, season, or episode assignments.
- [x] Persist manual match decisions.
- [x] Ensure later scans do not overwrite a confirmed manual mapping.
- [x] Support unmatched and incorrectly matched file recovery.

## 6. Data Model and Persistence

- [x] Map the proposed entities in `analysis.md` onto the existing database design.
- [x] Persist media sources and local media-file references.
- [x] Persist TMDB movie/show metadata.
- [x] Persist seasons, episodes, and file-to-media relationships.
- [x] Persist profile-scoped playback progress.
- [x] Persist profile-scoped personal ratings and watchlist entries.
- [x] Persist watch history if it is not adequately represented by existing records.
- [x] Add appropriate unique constraints and indexes.
- [x] Add safe database migrations and migration tests.
- [x] Ensure removing a local file does not automatically delete user ratings or TMDB metadata.
- [x] Avoid storing poster/backdrop binaries in the database.

## 7. Library Screens and Navigation

- [x] Add or adapt the Movies library view.
- [x] Add or adapt the TV Shows library view.
- [x] Add Continue Watching.
- [x] Add Recently Added and Recently Watched.
- [x] Add Unmatched Media.
- [x] Add movie detail pages with artwork, metadata, availability, rating, and playback actions.
- [x] Add TV show detail pages with season selection and episode lists.
- [x] Show local-file availability separately from metadata-only episodes.
- [x] Add search across movies, shows, and episode titles where available.
- [x] Add useful filters and sorting.
- [x] Add loading, empty, error, offline, and permission-denied states.
- [x] Reuse existing UI components, theme, localization, and navigation patterns.

## 8. Local Playback and Resume

- [x] Reuse the current player if it meets platform and format requirements.
- [x] Otherwise, evaluate and integrate a maintained compatible Flutter player.
- [x] Open the correct local file for a movie or episode.
- [x] Associate every playback session with the active profile and media target.
- [x] Save progress periodically and on pause, exit, and app lifecycle changes.
- [x] Resume from the last saved position.
- [x] Keep each episode's progress independent.
- [x] Calculate completion using a documented threshold.
- [x] Do not mark content watched merely because it was opened or seeked near the end.
- [x] Support manual mark-watched and mark-unwatched actions.
- [x] Update Continue Watching and Recently Watched after playback changes.
- [x] Handle missing files, unsupported formats, and player errors safely.
- [x] Avoid excessive database writes.

## 9. Profiles, Ratings, and Watchlist

- [x] Reuse the existing profile/account implementation.
- [x] Ensure progress, history, ratings, and watchlist are scoped to the active profile.
- [x] Add profile-specific personal ratings if not already present.
- [x] Clearly distinguish the user's rating from TMDB's community rating.
- [x] Do not claim personal ratings are submitted to TMDB unless account authorization and submission are implemented.
- [x] Add or adapt watchlist actions.
- [x] Verify profile switching refreshes all profile-scoped screens and data.
- [x] Test that one profile cannot read or modify another profile's records.

## 10. Upcoming Releases and Episodes

- [x] Identify suitable TMDB endpoints for upcoming movie releases and future TV episodes.
- [x] Prioritize upcoming episodes for shows already in the local library.
- [x] Display only dates supplied by reliable metadata.
- [x] Handle unknown dates without inventing a schedule.
- [x] Label upcoming items as release information, not locally playable content.
- [x] Apply consistent timezone-aware date formatting.

## 11. Performance, Reliability, and Privacy

- [x] Test scanning with large folders and thousands of files.
- [x] Test duplicate files and multiple versions of the same movie.
- [x] Test multi-part movies and non-standard episode numbering where supported.
- [x] Test moved, renamed, deleted, and inaccessible files.
- [x] Test revoked folder permissions.
- [x] Test TMDB offline, rate-limited, and incomplete responses.
- [x] Ensure cached library browsing and local playback work without TMDB connectivity.
- [x] Keep expensive scanning and network work off the UI thread.
- [x] Avoid logging private file paths or viewing history unnecessarily.
- [x] Request only the platform permissions required for the selected feature.
- [x] Verify no local video content is uploaded to external services.

## 12. Automated Tests

- [x] Unit-test filename normalization and parsing.
- [x] Unit-test movie/episode classification.
- [x] Unit-test match confidence and manual-match persistence.
- [x] Unit-test incremental scan behavior and duplicate prevention.
- [x] Unit-test playback progress and completion threshold.
- [x] Unit-test profile-scoped repository queries.
- [x] Integration-test folder selection and scanning.
- [x] Integration-test TMDB matching and manual correction.
- [x] Integration-test playback progress save and resume.
- [x] Integration-test profile switching and data isolation.
- [x] Integration-test missing files and offline metadata behavior.
- [x] Follow the repository's existing testing conventions.

## 13. Final Verification and Documentation

- [x] Run code formatter.
- [x] Run static analysis and resolve issues introduced by this work.
- [x] Run unit and integration tests.
- [ ] Build every currently supported platform. (Verified Android APK, macOS, and iOS `--no-codesign`; Windows/Linux/Web not built on macOS host)
- [ ] Test folder access and playback on real devices where possible. (Automated scanner/playback tests pass; interactive device QA pending)
- [x] Verify database migration from the existing app version.
- [x] Update `analysis.md` with final status and evidence.
- [x] Update this `tasks.md` checklist accurately.
- [x] Document required TMDB configuration and platform permission setup.
- [x] Document known limitations and remaining work.
- [x] Provide a final report listing changed files, migrations, dependencies, tests, builds, and limitations.
