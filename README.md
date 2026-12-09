# shelp

A shelf on your phone: a personal Android manhwa reader that brings several sources into one library.

- **Discover**: browse and search titles across the sources you enable.
- **Library**: what you are reading, with progress saved automatically; plus bookmarks and an archive of finished titles.
- **Reader**: vertical or paged reading that resumes exactly where you stopped, with switching between sources.

Personal project, not for distribution.

## Status

Version 0.3.0. Discover lists trending, popular and latest titles from Asura Scans and Mgeko, search works across both, and title pages show details and the full chapter list. A title can be bookmarked, added to a library list (Reading, On hold, Dropped) or marked as completed, which moves it to Archive. Reading is not built yet; the reader is the next step.

## Stack

Flutter (Android), Riverpod, Drift (SQLite), go_router.

## Run and test

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
dart run tool/asura_check.dart  # live check of the Asura source
```

After changing `lib/data/db/tables.dart`, regenerate the database code:

```
dart run build_runner build --delete-conflicting-outputs
```

## Documentation

Start at [docs/README.md](docs/README.md).

## License

MIT
