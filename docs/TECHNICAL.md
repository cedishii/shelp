# Technical notes

Status: **approved 2026-12-07.**

## Reader

- **Modes:** vertical continuous scroll (default for manhwa), and paged horizontal with left-to-right or right-to-left direction. Mode is remembered per title, with a global default.
- **Layout without jumps:** each page reserves space from its known aspect ratio (stored after first load, estimated before), so images arriving late do not move the scroll position.
- **Decode size:** images are decoded at screen width, not full resolution. This is the main memory saving for high-resolution strips.
- **Very tall strips:** a single image taller than the device texture limit is split into tiles at decode time.
- **Preloading:** the next few pages are fetched ahead; when the user passes about 70% of a chapter, the next chapter's page list and first pages are fetched.
- **Disk cache:** chapter images are cached with a size cap and oldest-first eviction. Covers use a separate, longer-lived cache.
- **Failure handling:** each page has its own retry; one failed image does not block the chapter.

## Progress saving

Position is written to `progress`:

- about every 2 seconds while the position is changing (debounced),
- on every chapter change,
- when the app goes to the background (`paused`/`inactive` lifecycle),
- when the reader closes.

Because of the periodic write, a crash or Android killing the app loses at most a couple of seconds. A chapter counts as read when the user reaches its end (or passes 95%). Starting a title with no status sets it to Reading automatically.

## Background update checks

- workmanager runs a periodic job (default every 6 hours, on unmetered network; both configurable) that refreshes "latest" data for titles in Reading.
- Only HTTP-mode data can be checked in the background. Sources that need browser mode refresh fully when the app is opened.
- Android may delay or skip background jobs to save battery, so the app also refreshes on launch.
- New chapters show as badges in Library; notifications are optional and off by default.

## Networking

- One dio client with a per-source rate limiter, retry with backoff for transient errors, and a response check that turns challenge pages into `ChallengeRequired`.
- One in-app browser session shared by all browser-mode fetches, with its own persistent cookies.

## Testing strategy

All automated tests run headless (no app window, no synthetic input).

| Layer | Tests |
|---|---|
| Parsers | Unit tests against saved sample pages in `test/fixtures/<source>/` |
| Core logic | Title normalizer, chapter number parser, title matching, chapter matching, progress rules |
| Database | DAOs and every migration against an in-memory SQLite |
| Repositories | Fake `Source` implementations; cache and error behaviour |
| Widgets | Key screens in loading, empty, error and loaded states; golden images for the design system components |
| Live source check | A manually run script that hits the real site once per page type and reports which parsers still work. Not part of the normal test run |
| On device | A short manual checklist per milestone, run by the user on the phone |

`flutter analyze` and `flutter test` must pass before any commit.

Database tests use an in-memory SQLite through `NativeDatabase.memory()`. Widget tests override `sharedPrefsProvider` and, where needed, `sourceRegistryProvider` with fakes; see `test/app/shell_test.dart`.
