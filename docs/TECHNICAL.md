# Technical notes

Status: **approved 2026-12-07.**

## Reader (built 2026-12-09)

- **Two modes**, switched from the reader's top bar or Settings and remembered: scrolling (one strip, pages under each other) and pages (one per screen, swiped, pinch to zoom; a long strip scrolls inside its page).
- **Scrolling mode** uses `scrollable_positioned_list`, because it can open at a given page and reports which page is under the top of the screen. Two screens of pages beyond the visible area are kept built, so images are fetched before they are reached.
- **Images** come through `cached_network_image` (disk cache), with the headers the source asks for. A page that fails shows a retry button and does not stop the chapter.
- **Layout before loading:** when the source states image sizes (Asura does), each page reserves its exact height, so nothing jumps and resuming is exact. Without sizes (Mgeko, Madara sites) a page takes a placeholder height until it loads.
- **Very tall images** are drawn as one image. The engine scales an image down if it exceeds what the device can draw, so the worst case is softness, not a crash. Slicing is the fallback if the phone shows that.
- **End of chapter:** a card with Next chapter; on the newest available chapter, Mark as completed and Back to the title. A locked next chapter is named, never opened.
- The screen stays on and system bars are hidden while reading. Tapping shows or hides the controls.
- Each chapter is its own reader screen; moving to another chapter replaces it.
- **Planned earlier, not built yet:** right-to-left paging, a mode remembered per title, fetching the next chapter ahead of time, a size cap on the image cache, zoom in scrolling mode, and switching source inside the reader (milestone 4).

## Progress saving (built 2026-12-09)

- The position is the page under the top of the screen plus how far into that page (0 to 1).
- It is written about once a second while it changes, and at once when the app is put away or the reader closes.
- Opening a chapter stores the title and moves it to Reading, unless it is already Reading or Completed.
- Reaching the end card marks the chapter read. Read state is keyed by chapter number (`n:12.5`), so it will carry across sources; chapters without a number are keyed by their source key.
- Resuming opens the saved page; with known image sizes, at the saved offset.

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
