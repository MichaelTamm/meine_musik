## Commands

```bash
make init             # First-time setup: flutter pub get + code generation
make flutter_pub_get  # Download dependencies
make generate_code    # Re-run Pigeon + build_runner after model/schema changes
make lint             # Check if *.dart file are correctly formatted, run `flutter analyze`
make test             # Run Flutter tests
make clean            # Remove all generated files and build artifacts
make format           # Format Dart code only
```

**When to regenerate code:**

- After editing `pigeons/MeineMusikPigeonApi.dart` (Pigeon model/host API changes) → `make generate_code`
- After editing `lib/drift/database.dart` (schema changes) → `make generate_code`
- After editing files in `lib/riverpod` directory → `make generate_code`

Generated files end in `.g.dart` or `.drift.dart` — do not edit them manually.

## Architecture

Riverpod for state, Drift for SQLite, and Pigeon for the Dart↔Java bridge.

**`lib/ui/`** — Presentation only. Four tabs (Playlists, Albums, Artists, Folders) plus a PlayerWidget.

**`lib/riverpod/`** — All app state lives here as `@Riverpod`-annotated providers:

- `player_state.dart` — Current song, playlist, position, repeat mode, play/pause state
- `playlists.dart` — All songs, favorites, user-created playlists; whitelist/blacklist logic
- `media.dart` — Audio file discovery, MusicBrainz metadata, thumbnail fetching/caching
- `database_providers.dart` — Drift DAO access

**`lib/model/`** — Domain types. `Playlist` is an abstract base with subclasses: `AlleLieder`, `Favoriten`, `Album`, `KuenstlerSongs`, `ManuallyCreatedPlaylist`, `Wiedergabeliste`. `Song` is a typedef
for the Pigeon-generated `AudioFile`.

**`lib/drift/database.dart`** — SQLite schema: `Favorites`, `Playlists`, `PlaylistItems`, ...

**`lib/services/`** — Thin wrappers: `AudioService` (Pigeon bridge), `AudioPlayerWrapper` (audioplayers), `MusicBrainz`/`CoverArtArchive`/`TheAudioDB` (HTTP API clients).

**`pigeons/MeineMusikPigeonApi.dart`** — Pigeon definition for the platform channel. `AudioFile` data class and `MeineMusikNativeMethods` host API (`findAll()`, `getAlbumCover()`).

**`android/.../MeineMusikNativeMethodImpl.java`** — Android implementation: queries MediaStore for audio files, uses `MediaMetadataRetriever` for covers.

### Global singletons (declared in `env.dart`, initialized in `main.dart` for production code and in `flutter_test_config.dart` for test code)

`applicationDocumentsDirectory`, `applicationCacheDirectory`, `audioService`, `coverArtArchive`, `db`, `logic`, `musicBrainz`, `riverpodContainer`, `theAudioDB`

- `riverpodContainer` is a single long-lived instance in production (created in `lib/main.dart` before `AudioService.init()` and `audioHandler.init()`, and passed to `UncontrolledProviderScope` in `lib/ui/MeineMusikApp.dart`), so helpers do not need to guard against it being replaced at runtime. In tests, `test/flutter_test_config.dart` assigns a fresh `ProviderContainer.test()` per test (replaced by `tester.startApp()` when overrides are needed).

### Comment style

- Use comments sparingly — only to explain *why* something is done, never *what* or *how* (the code expresses that itself).
- Comments for code in the next line(s) end with " ..."

### Key conventions

- Prefer methods from `lib/utils.dart` over similar methods from Dart SDK or third party packages.
- Prefer `String` over `String?` — the empty string (`''`) already encodes "no value".
- Do not call `ref.watch(...)` after an `await` inside Riverpod providers — in Riverpod 3 this can throw `UnmountedRefException` if the provider was rebuilt or disposed during the async gap, and `riverpod_lint` does not flag it. Call all `ref.watch(...)` synchronously before awaiting (e.g. via `Futures.tuple2`/`Futures.tuple3`). Do not guard `ref.watch(...)` after an `await` with `ref.mounted`.
- Use [spot](https://pub.dev/packages/spot) package for widget tests.
- Tests that (transitively) read Riverpod providers backed by Drift `.watch()` streams (e.g. `playlistsProvider`, `favoritenProvider`)
  must use `testWidgets` with `tester.pumpAndSettle()` — not plain `test()`. Drift's stream mechanism uses internal timers to schedule
  the initial query; these timers only fire when the test framework pumps the scheduler, which `pumpAndSettle()` does but a plain
  `await` in `test()` does not.
- Always use `RecordPlaybackHttpClient` (`test/RecordPlaybackHttpClient.dart`) by running the Flutter test to record HTTP responses under `test/.http-recordings/` — never use temporary scripts (e.g. Python or `curl`) written by an AI agent to record them.

## Version name and build number
- The version name follows semantic versioning: MAJOR.MINOR.PATCH
- The version in [pubspec.yaml](pubspec.yaml) is the next expected version plus the suffix "-dev"
- Whenever a release is built and uploaded to Google Play the Fastfile makes sure:
  - that the "-dev" suffix is stripped from the version found in `pubspec.yaml`
    before it is passed to Shorebird and Google Play
  - The patch level of the version in `pubspec.yaml` is increased by one when the release is done
- The build number is derived from the number of commits in `trunk` when a release is done
- For Shorebird OTA patches (`shorebird patch`), neither [pubspec.yaml](pubspec.yaml) nor the build number
  is changed; the target is always the exact `MAJOR.MINOR.PATCH+BUILD` of the last release
- To be able to display the current patched version in the Flutter app, we pass the commit count via
  `--dart-define=COMMIT_COUNT=#{patch_commit_count}` to `shorebird_patch` in the [Fastfile](android/fastlane/Fastfile)
- The logic for displaying the current version in the Flutter app is:
  - if the version ends with '-dev' it is displayed as it is
  - else if String.fromEnvironment('COMMIT_COUNT') is not empty `${version}+${commitCount}` is displayed
  - else `${version}+${buildNumber}`
