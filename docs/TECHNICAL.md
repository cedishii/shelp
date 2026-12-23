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
- **Manga reads differently** (built 2026-12-09): manga and manhwa/manhua each have their own mode setting. Manga defaults to pages, and in pages mode it turns right to left.
- **Planned earlier, not built yet:** a mode remembered per title and zoom in scrolling mode. (Fetching the next chapter ahead and a cache of its own for pages were built 2026-12-22; see Speed.)

## Shelves: manga apart from manhwa and manhua (built 2026-12-09)

- One switch, "Manhwa & Manhua" or "Manga", at the top of Discover, Search, Library, Bookmarks and Archive. It is app-wide and remembered (`shelf` preference).
- A title goes on the manga shelf only when its source is marked as publishing manga (`SourceInfo.publishesManga`) **and** states the type as manga (`shelfOf` in `lib/core/comic_kind.dart`). Scanlation sites label types carelessly: Vortex Scans marks a Korean series "MANGA", and Madara-theme sites often default every title to "Manga". So a label alone is not trusted. No built-in source is marked yet (user, 2026-12-09: none of the added sites carries manga), so the manga shelf is empty until a manga source is added. A missing or unknown type goes with manhwa and manhua, because most sources here publish those. Library titles use the type stored with the title, else the one stored with its listing.
- Search shows how many results matched on the other shelf, so nothing seems missing.

## Reading on another site (built 2026-12-09)

- "Read on another site" on the title page and in the reader's top bar. It asks every other switched-on source for the title's name, at once. Exact name matches are listed first. The name can be edited to try another name the series goes by.
- A source whose search is off (Toonily) is asked for the series page at the address the name would most likely have (`solo-leveling` for "Solo Leveling"). That is an ordinary page fetch, not its search.
- Picking a listing **links** it to the title (`linkListing`, recorded as `manual`): library list, bookmark, read marks and the reading position are then shared. Linked listings are shown first the next time.
- From the reader, the same chapter number is opened on the chosen site, replacing the current reader. If that site lacks the chapter or has it locked, its title page opens instead, with a note.
- The position belongs to the title. It records which site it was left on. A title page on another linked site continues at the chapter with the same number; the exact page is kept only on the site where it was left, since page breaks differ between sites.
- Automatic linking by matching names (milestone 4) is still not built; links are made by the user.

## Smoothness (2026-12-09)

The user reported occasional lag. Changes made without a profiler on the phone, aimed at the likeliest causes:

- *(Replaced 2026-12-22, see Speed.)* **Requests to a site run one at a time** (`RequestLane`): per host for plain requests, one lane for all in-app browser pages, 900 ms apart. Work started inside `inBackground` (the check for new chapters) waits behind anything the user opens, gives up after 15 s instead of 30, and a background browser page that is loading is stopped (`SetAside`) when the user opens a page. A set-aside check is tried again next time, not held back for an hour.
- **Failures say why**: `SourceOffline.reason` tells no connection, address not found (offline or blocked by the network), too slow, connection cut, insecure connection (such as a Wi-Fi sign-in page) and server error apart, from Dart's socket errors and the browser's `net::ERR_` codes (`net_errors.dart`).
- **Failed pages load again on return to the app** (`RetryOnResume`), for failures that may pass by themselves. A verification, a changed site or a missing page wait for the user.
- **Discover shows last time's lists at once** and asks a site again only when its copy is old: one hour for Latest updates, 12 hours for the other lists. Each site fills in when it answers; none waits for another. Search works the same way. These requests run in the background lane, behind anything the user opens. Pull down to ask every site again.
- **Small covers** (`smallCover`): Asura and Vortex publish a 400-wide version for their own pages; the full ones run up to 3 MB. The full cover is the fallback. Covers have their own cache (`coverCache`, 800 files, 60 days), so reader pages do not push them out.
- **The in-app browser reads a page as soon as its HTML is there** and then leaves it, so its pictures and adverts are not downloaded.
- **A site that asks for a verification is left alone by background work** for 12 hours (`VerificationNotes`), until the user completes it or pulls to refresh Discover.
- **Copies of a title are used without a request** while recent: details 12 hours, chapter lists 30 minutes.
- **The check for new chapters** runs at most every three hours per title. Sources with `NewestChapters` (Asura) answer it from a light listing request; the whole list is loaded only when there is something new.
- **A title page shows the copy from the last visit first** (`SavedListings`), then the site's answer. `newestOf` picks between the two; a failed refresh leaves the copy in place. The Continue button needs only the saved place, so it does not wait for the site even without a copy. The reader starts from the copies as well. A title counts as caught up only after the site's own list agrees, or the site cannot be reached.
- **Covers are decoded at the size they are drawn** (`memCacheWidth` from the layout width and pixel ratio). Covers are published at 600 to 1280 pixels wide and shown about 116 wide; decoding them whole made grids stutter and pushed reader pages out of the image memory.
- **Reader pages wider than the screen are decoded at screen width.** Pages of unknown width are left alone, so a narrow page is never scaled up.
- **The title page no longer rebuilds while you read.** It sits under the reader and watched the saved position, which changes every second; it now watches only which chapter you are on.
- **Tabs fade in** (180 ms) instead of cutting over.

## Speed (2026-12-22)

The user found the app very slow. Measured first, then changed; numbers below are from a headless Android emulator against the real sites, fresh install.

**How to measure.** Build with `--dart-define=SHELP_TRACE=true` and the app prints `SHELPT <ms> <what>` lines (`lib/core/trace.dart`): every request with its queue wait, time and size, every in-app browser page, parsing time, slow frames, and when each reader page appears. Off, it costs nothing. `integration_test/perf_test.dart` drives the main paths against the real sites (Discover, three titles, a chapter, scrolling, Next, then a simulated reopen and Continue):

    flutter drive --profile --dart-define=SHELP_TRACE=true --driver=test_driver/integration_test.dart --target=integration_test/perf_test.dart -d <device>

then `adb logcat -d | grep SHELPT`. It needs the network and takes about five minutes; it is not part of `flutter test`. Note that `flutter drive` installs the app fresh, and the reopen step inside it is slow for a reason a real restart does not have (the old database is still closing); time a real reopen with `adb shell am start -W` instead.

**What was slow, and what changed:**

| Path | Before | After | Cause and change |
|---|---|---|---|
| Asura title page, chapter list | 7.4 s | 2.0 s | Details ran three searches every time, because the site stopped sending other names (SOURCES.md). One is enough |
| Asura chapter, page list | 1.9 s | 1.0 s | The reader asked for the chapter list before the pages, which on Asura meant loading a second chapter page first. Pages go first now; on Asura the list then comes with them |
| Toonily title page | 6.2 s | 3.0 s | The series page was loaded twice (details, then chapters) and plain HTTP was tried and refused first |
| Next chapter | 1–3 s | instant | Read ahead (below) |
| Discover, first titles on a fresh install | 4.0 s | 2.5 s | Requests queue differently (below) |
| Discover, reopening the app | | 0.3 s after the first frame | Saved lists, as before |
| Mgeko in Discover | missing | 180 titles | The site changed its list page (SOURCES.md) |

- **Requests the user waits for never wait for background work** (`RequestLane`). Per site, the user's requests run one after another and background work one after another, side by side; background work starts only while the user has nothing waiting. Starts are spaced 300 ms for the user, 900 ms for background work. Before, one queue per site ran everything in turn, so a title page could wait behind a Discover refresh.
- **Two in-app browsers**: one for the user's pages, one for background work (SOURCES.md, browser session). The old one-at-a-time browser made every browser page of every site wait in one line, and had to stop background pages (`SetAside`) to let the user through; that no longer happens.
- **Reading ahead.** When a chapter's page list arrives, its first four pages are downloaded one after another in reading order (in parallel they slowed page 1 down). At 40% of a chapter, the next chapter's page list and first four pages are fetched. A title page fetches the page list (not the pictures) of the chapter Continue points to. These run as the user's own requests, since the reader may wait on them. Chapter pages have their own cache (`pageCache`: 600 files, 14 days), apart from covers.
- **Large pages are parsed off the screen's thread**: Asura's home page is 1 MB and took 190 ms to parse, about a dozen dropped frames, every time Discover refreshed it.
- **Nothing rebuilds every second while reading.** Saving the place touches the progress tables every second. The Library, Bookmarks and Archive lists and the title page's read marks watched those tables and were rebuilt each time with the same content; their streams now pass on only real changes.
- **Discover compares names once.** Leaving library titles out of Discover normalizes every listed name; the normalizer compiled its patterns on every call and is now remembered per name (about 40 ms for 400 names on a computer before, nearly nothing after the first time).
- **Still slow, and why:** the first picture of a chapter. Asura pages are strips of about 1 MB (940 by 16,000 px); on the emulator the first one takes several seconds to arrive and about 0.8 s to decode. Reading ahead hides this from the second chapter on.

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

## New chapters

`NewChapters` (`data/repos/new_chapters.dart`) asks for the chapter list of every title that waits in Bookmarks, on the site it was last read on.

- It runs when the app opens, returns to the front, or Library is opened; each title at most once every three hours (`source_entries.chapters_fetched_at`). Pulling down asks again after a minute. There is no background work: nothing is checked while shelp is closed.
- Sites are asked side by side, one title at a time on each. A site that wants verification, limits requests or is unreachable is left alone for the rest of the round.
- The title returns when the chapter after the last one read exists and is not locked, so an early-access chapter counts once it opens.
- `Source.chapters(fresh: true)` skips a source's own memory. Only Asura keeps one.
- Titles bookmarked by hand, or before v2, are judged on their first check: waiting if they were read to the end, or if the next chapter came out on or after the day they were last read.
