# Meine Musik Android app

_Table of contents:_

<!-- toc -->

- [Release on Google Play](#release-on-google-play)
- [Shorebird OTA Patch](#shorebird-ota-patch)

<!-- tocstop -->

## Release on Google Play

A full release builds a new Android App Bundle via Shorebird, uploads it to Google Play and Sentry, and bumps the `-dev` patch version in `pubspec.yaml`.

Prerequisites:
- You are on the `trunk` branch with no uncommitted changes.
- `shorebird` is authenticated (`shorebird login`) and `sentry-cli` is installed.
- The following environment variables are set:
  `MEINE_MUSIK_KEYSTORE_PATH`, `MEINE_MUSIK_KEYSTORE_PASSWORD`, `MEINE_MUSIK_UPLOAD_KEY_ALIAS`, `MEINE_MUSIK_UPLOAD_KEY_PASSWORD`, `MEINE_MUSIK_FASTLANE_ACCOUNT_JSON_PATH`, `MEINE_MUSIK_SENTRY_AUTH_TOKEN`.

1. Build and upload a new version to Shorebird, Google Play, and Sentry using fastlane:
```bash
make clean && make && make lint && make test
cd android
gem install bundler # optional if bundler is not already installed
bundle update --all # optional to update all gems to the latest version
shorebird upgrade # optional to update shorebird
bundle exec fastlane update_plugins # optional to update fastlane plugins
bundle exec fastlane release
```
This will:
- Strip `-dev` from the version in `pubspec.yaml` (e.g. `2.0.1-dev` → `2.0.1`) and use the commit count on `trunk` as the build number.
- Run `make init` and `shorebird release android`.
- Upload the `.aab` to the `internal` track (as a draft) on Google Play and upload build/debug metadata to Sentry.
- Bump the patch level in `pubspec.yaml` (e.g. `2.0.1-dev` → `2.0.2-dev`) and commit the change.

2. Prepare a new release in the Google Play Console, and submit it for review:
https://play.google.com/console/u/0/developers/8809094835044872950/app/4972821853502283296/app-dashboard

## Shorebird OTA Patch

For Dart-only fixes or changes that do not modify native Android/Java code or plugins, you can ship an over-the-air patch directly to users without a Google Play release.

Prerequisites:
- `shorebird` is authenticated (`shorebird login`).
- The signing environment variables are set:
  `MEINE_MUSIK_KEYSTORE_PATH`, `MEINE_MUSIK_KEYSTORE_PASSWORD`, `MEINE_MUSIK_UPLOAD_KEY_ALIAS`, `MEINE_MUSIK_UPLOAD_KEY_PASSWORD`.

Run the `patch` fastlane lane:
```bash
cd android
bundle exec fastlane patch
```
This will:
- Automatically look up the latest `MAJOR.MINOR.PATCH+BUILD` release on Shorebird (you can override this with `release_version:2.0.0+123`, and optionally pass `track:staging` instead of the default `stable`).
- Leave `pubspec.yaml` and the release's build number unchanged.
- Run `make init` and `shorebird patch android` with `--dart-define=COMMIT_COUNT=<trunk commit count>` so the app displays `<version>+<commitCount>` after applying the patch.
