# shelp

A shelf on your phone: a personal Android manhwa reader that brings several sources into one library.

- **Discover**: browse and search titles across the sources you enable.
- **Library**: what you are reading, with progress saved automatically; plus bookmarks and an archive of finished titles.
- **Reader**: vertical or paged reading that resumes exactly where you stopped, with switching between sources.

Personal project, not for distribution.

## Status

Milestone 0 (foundation) is built: the four-tab shell with dark and light themes, a text size setting, the searchable source picker, the database, and the source interface. No source is installed yet, so the tabs show their empty states. Next is milestone 1: the Asura source and Discover.

## Stack

Flutter (Android), Riverpod, Drift (SQLite), go_router.

## Run and test

```
flutter pub get
flutter analyze
flutter test
flutter build apk --debug      # build/app/outputs/flutter-apk/app-debug.apk
```

After changing `lib/data/db/tables.dart`, regenerate the database code:

```
dart run build_runner build --delete-conflicting-outputs
```

## Documentation

Start at [docs/README.md](docs/README.md).

## License

MIT
