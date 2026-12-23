# shelp

A shelf on your phone: a personal Android manhwa reader that brings several sources into one library.

- **Discover**: browse and search titles across the sources you enable.
- **Library**: what you are reading, with progress saved automatically; plus bookmarks and an archive of finished titles.
- **Reader**: vertical or paged reading that resumes exactly where you stopped, with switching between sources.

Personal project, not for distribution.

## Status

Version 1.6.0. Title pages and chapters open much faster, the next chapter is ready before you reach it, and pages you open never wait behind background checks. Discover and search cover Asura Scans, Mgeko, Toonily, Vortex Scans, ManhuaTop, ManhuaPlus and Mist Scans, with manga on its own shelf apart from manhwa and manhua. A chapter can be moved to another site that has the same title, and your place follows. Discover leaves out titles already in your library, and their copies on other sites; search shows results as you type. The reader has Previous, Chapters and Next at the bottom, within reach of the thumb, and shows the chapter you are on next to the newest one; on the newest chapter Next becomes Library. Discover opens with the lists from last time and only asks a site again when they are old, and covers load in small versions, to save time and data. Library lists put the title read last first (marked Recently viewed), and a title you are caught up on moves from Reading to Bookmarks to wait for new chapters, then comes back to Reading when one is out. Chapters open in a reader with a scrolling mode and a paged mode; your place is saved while you read, starting a chapter adds the title to Reading, and the title page offers Continue at once, from what the phone already knows. Title pages open from a saved copy while the site is asked again, pages you open go ahead of background checks, failed pages load again when you come back to the app, and errors say what went wrong. Titles can be bookmarked, moved between library lists or marked as completed (Archive), and sources can be switched off in Settings.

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
