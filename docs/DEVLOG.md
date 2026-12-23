# Development log

Newest first. One entry per working session: what changed, what was decided, what is next.

## 2026-12-07

- Created the repository (private, `cedishii/shelp`) with README, `.gitignore` and LICENSE.
- Decided: Android only, Flutter, Asura Scans as the first source.
- Checked Asura with plain HTTP requests: home and browse pages load; series and chapter pages return 403 and need a browser verification. Recorded in SOURCES.md.
- Wrote the proposed architecture, database schema, source integration design, UI/UX direction, technical notes and roadmap.
- User reviewed the seven decisions. Approved: tabs (with search, profile and settings in the top bar), browser-session reading, mock first. Revised: sources become three kinds including add-by-URL on template engines; sources get a user-set priority order and primary flag instead of a fixed second source. Left to the developer: bookmark as a flag, exact-match linking. Docs updated.
- Built the four-screen visual mock (Discover, Library, Title page, Reader) as a design canvas; link in UI-UX.md.
- User accepted the mock with changes: searchable source picker instead of chips (100+ sources expected), light/dark themes and text size, a Mark as completed button, and stronger title matching across differently named listings. Docs updated.
- **Milestone 0 built.** Flutter project (Android only, `com.cedishii.shelp`); Riverpod 3.5, go_router 18.1, Drift 2.35; Inter and Space Grotesk bundled as variable fonts (OFL licences beside them in `assets/fonts/`).
  - Design tokens and Material theme for dark and light; theme choice and text size (85% to 130%) saved in shared_preferences and applied app-wide.
  - Four-tab shell with per-tab state, top-bar Search / Profile / Settings, empty states on every tab, searchable multi-select source picker.
  - Database schema v1 (all tables in DATABASE.md) with foreign keys on; generated code is committed.
  - `Source` interface, models, typed exceptions and registry (empty until milestone 1).
  - Title normalizer and chapter-number parser with tests.
  - 31 tests pass, analyzer clean, debug APK builds. Not yet run on a phone.
- Not built in milestone 0, by design: any real source, the title-matching scorer beyond normalization, the reader.
- Released v0.1.0 (prerelease with APK). Repository made public for the day at the user's request so the APK could be downloaded on the phone; to be set back to private.
- **Milestone 1a built.** Studied Asura's listing pages (details in SOURCES.md): they embed structured data, including alternative names, author and premium flags.
  - `AsuraSource` in HTTP mode: trending, popular, latest, search, details. Live check (`dart run tool/asura_check.dart`) passed on every part.
  - Network layer with per-host spacing of requests and typed failures; a verification page becomes `ChallengeRequired` and is never worked around.
  - Catalog cache in the database: fresh for 15 minutes, stale copy shown if a refresh fails.
  - Discover with real sections, pull to refresh, per-section failure with retry; search across selected sources; title page with details, other names and the newest chapters (locked ones marked).
  - Bookmarks work end to end and survive restarts. Opening a title stores its names as aliases for later matching.
  - Source requests are not retried automatically (the state library's default was switched off for them).
  - Fixed: the Android app had no internet permission in release builds.
  - 64 tests pass, analyzer clean. Version 0.2.0. Not yet run on a phone.
- Split milestone 1: the chapter list and reading need the verification flow, which cannot be developed without real copies of those pages and a phone to test on.

## 2026-12-08

- The user saved two chapter pages from a desktop browser. They turned out to carry the whole chapter list as well as the page images, so no series page is needed (details in SOURCES.md). Saved pages are kept in `samples/`, which is ignored by git.
- **Milestone 1b built.**
  - `AsuraSource.chapters()` and `pages()`: chapter list from one chapter page, page images with their sizes, locked chapters refused without a request. Checked against both saved pages with `dart run tool/asura_samples.dart`: 121 chapters, 24 and 12 pages.
  - Browser session (`SourceBrowser`, off-screen web view) and a verification screen the user completes when the site asks for a check.
  - Title page shows the full chapter list, with the newest few from the listing while it loads, and a card to verify or retry when it cannot load.
  - Decided: `webview_flutter` instead of `flutter_inappwebview`, which did not build with the current Android Gradle plugin. Recorded in ARCHITECTURE.md.
  - Found: chapter images are strips up to about 16,400 px tall. The reader must draw them in slices; noted for milestone 2.
  - The whole project now follows `dart format`, so some files changed in layout only.
  - 79 tests pass, analyzer clean, release APK builds (22 MB for 64-bit ARM). The web view parts cannot be tested from the computer and have **not** been run on a phone.

## 2026-12-09

- Released v0.2.0. The user tested it on the phone: the chapter list loads and bookmarks work. That confirms the off-screen web view reads Asura's chapter pages.
- User asked for Mgeko and comix.to, for more sites, and for a way to use the Library and Archive tabs, which had no controls yet.
- **Mgeko added** as the second source, HTTP only (details in SOURCES.md). Live check passed on every part: 50 titles per listing, search, details, 88 and 208 chapters on two series, 54 pages.
- **comix.to studied and not added.** Its chapter data sits behind a guarded data service; reading it would mean working around an access control. Recorded in SOURCES.md with an alternative.
- **Library controls built**, ahead of the reader because the user asked: a library button on the title page (Reading, On hold, Dropped, Completed, Remove), a visible Mark as completed button, Library segments and Archive showing their titles. Bookmark stays independent of the status.
- Titles from Asura and Mgeko are separate entries for now; linking the same series across sources is still milestone 4.
- Fixed: the verification-page check also matched ordinary pages that load a script from the same protection; it now looks for what only a verification page has.
- 96 tests pass, analyzer clean. Version 0.3.0. The new parts have not been run on a phone.
- Released v0.3.0. User asked for six more sites, for sources to be removable, and for the reader, to go out as version 1.0.
- **Reader built (milestone 2)**: scrolling and paged modes, page preloading, position saved about once a second and on leaving, resume, automatic move to Reading, Continue button and read marks on the title page, end-of-chapter card. Details in TECHNICAL.md.
- Decided: tall strips are drawn as one image for now instead of slices (reasoning in TECHNICAL.md). To be judged on the phone.
- **Sources screen** in Settings: each source has a switch; a source that is off leaves Discover and search, and its saved titles stay.
- **Madara template engine** added, with **Toonily** as its first site. Toonily answers the app's plain connection with a verification page, so it is read through the browser session.
- The other five sites were checked and are not added yet; what each needs is in SOURCES.md. comix.to remains not added, for the reason recorded earlier.
- 128 tests pass, analyzer clean. Version 1.0.0. The reader, the Sources screen and Toonily have **not** been run on a phone.
- **Next:** phone test of the reader; then hand-written sources for Vortex Scans, DivaScans and ManhuaTop.
- Released v1.0.0. User tested on the phone: Toonily works, and the library statuses (Completed, On hold, Hiatus, Reading) work. User asked why the other sites were not added, and for some optimization.
- **Vortex Scans, DivaScans and ManhuaTop added**, all over plain HTTP from ordinary pages (their `/api/` is closed by robots rules). A shared helper reads data that framework-rendered pages embed. Live check passed on every part for all three. Details in SOURCES.md.
- Decided: DivaScans pages delivered scrambled for the site's own reader are treated as locked, not rebuilt. The locked message now says so.
- comick.dev checked: a tracker that states it hosts no chapters. Not a source.
- 144 tests pass, analyzer clean. The three new sources have not been run on a phone.
- User asked for a manga shelf apart from manhwa/manhua, for DivaScans' scrambled chapters to go (or the whole site if most is unreadable), for MangaPlus, for comix.to's protection to be worked around if harmless, for comick.dev's tracked sites, for more sites from scanlation directories, and for switching sites while reading.
- **DivaScans removed.** Survey and reasons in SOURCES.md.
- **MangaPlus not added**: its service bans automated clients by its terms. comick.dev hosts and links no chapters. comix.to stays out: its protection is a deliberate bot check, and imitating a person to pass it is working around an access control, which shelp does not do even with the user's go-ahead.
- **Shelves built**: Manhwa & Manhua / Manga switch across Discover, Search and the library lists. Manga has its own reader mode, defaulting to pages turned right to left.
- **Reading on another site built**: search other sources from the title page or the reader, link the pick, and open the same chapter there. Position and read marks are shared by the title.
- **Scanlation directory**: MangaUpdates' group list gave 99 group websites. ManhuaPlus added as a Madara record (live check passed). Four more Madara sites need the theme's separate chapter-list request; five sites use the MangaReader theme, which needs a second engine. Details in SOURCES.md.
- MistScans: a saved chapter page was studied. A saved series page and listing page are still needed.
- User saved the Mist Scans series and listing pages and reported occasional lag.
- **Mist Scans added**, browser session only. The browser session can now wait for an element a page's script fills in, which its chapter list needs. Its chapter list is untested until the phone.
- **Smoothness**: covers decoded at drawn size, wide reader pages at screen width, the title page under the reader no longer rebuilds every second, and tabs fade. Details in TECHNICAL.md.
- 151 tests pass, analyzer clean.
- Released v1.1.0. User found non-manga on the Manga shelf. Cause: sites' own type labels (Vortex marks a Korean series "MANGA"; Madara sites often default to "Manga"). Fixed: a manga label counts only from a source marked as publishing manga, and none is yet. 153 tests pass.
- **Brand, release 1.2.0.** The user supplied the logo, icon and palette (`assets/`): orange `#E2703A`, ink `#1F2430`, paper `#F4F1EA`.
  - Theme tokens moved to the brand palette in dark and light; text on the orange is ink, not white, for contrast.
  - Discover header shows the logo (dark-background version in dark mode).
  - Adaptive launcher icon (orange background, white mark, monochrome layer for themed icons), made with flutter_launcher_icons; `tool/make_icon_foreground.dart` cuts the mark out of the app icon.
  - Launch splash is the mark on orange, including the Android 12+ splash.
- User feedback on 1.2.0: Reading was not ordered by last read; a caught-up, bookmarked title stayed in Reading; no way to change chapter from inside the reader.
  - Library lists and Bookmarks are ordered by the latest activity (last read, moved, bookmarked or added).
  - Reading and Bookmarks no longer overlap: finishing the newest readable chapter moves a title to Bookmarks; bookmarking a title in Reading moves it; starting to read moves it back; completing clears the bookmark. Rules in UI-UX.md.
  - The reader has a Chapters button: a sheet with every chapter, scrolled to the current one, with read and locked marks. The chapter row is shared with the title page (`chapter_row.dart`).
  - 158 tests pass, analyzer clean.

## 2026-12-10

- User feedback on 1.2.1: a Vortex description showed raw HTML; Discover kept showing titles already in the library; asked for a "Recently viewed" label and search suggestions while typing.
  - Descriptions are turned into plain text (`core/plain_text.dart`), in the Vortex source and again on the title page for any source.
  - Discover leaves out titles in the library and their copies on other sites (`LibraryRepo.watchKnown`, matched by listing, normalized name and aliases). Search is unchanged.
  - The first card in Reading has a boxed "Recently viewed" label.
  - Search follows typing: three characters, a 450 ms pause, previous results kept while the next load.
  - 165 tests pass, analyzer clean.

## 2026-12-11

- User request: a caught-up title goes back to Reading when a new chapter comes out, shown after the recently viewed title and before the rest. Built; rules in UI-UX.md, mechanism in TECHNICAL.md.
  - Schema v2 (two columns), with a migration test on a v1 file.
  - Library cards open the site the title was last read on, where the new chapter is.
  - 176 tests pass, analyzer clean. Not yet run on a phone.

## 2026-12-12

- User feedback on 1.3.0: the Continue button takes long to appear. It waited for the details and then the full chapter list.
  - Both are now kept on the phone per title and shown at once while the site is asked again. Details in TECHNICAL.md and DATABASE.md; no schema change.
  - Without a copy, Continue appears from the saved place alone.
  - 184 tests pass, analyzer clean. Not yet run on a phone.
- User agreed to the robustness fixes offered after the mobile-data report.
  - Pages the user opens go ahead of the background check for new chapters, which gives up sooner and is stopped for them.
  - Failed pages load again when the user comes back to the app.
  - Connection errors name their cause. Details in TECHNICAL.md.
  - 193 tests pass, analyzer clean. Not yet run on a phone.
- Released 1.3.1 with both changes.

## 2026-12-13

- User feedback on 1.3.1: still very slow on opening, seems to load everything at once, and worried about data.
  - Causes: every Discover row waited for the slowest site; all lists were asked again after 15 minutes; full-size covers (up to 3 MB each); the in-app browser downloaded whole pages with pictures and adverts.
  - Fixed as described in TECHNICAL.md.
  - Measured on a headless Android emulator against the real sites, the app's own traffic, 1.3.1 against this: first open 10.5 to 6.9 MB, second open 16 minutes later 2.7 MB to 0, opening an Asura title 13.3 to 2.8 MB, then its first chapter 19.0 to 6.6 MB.
  - 200 tests pass, analyzer clean. Not yet run on the user's phone.
- User request: chapter selection and previous/next within reach at the bottom of the reader, and a clear button in search. Both built; see UI-UX.md.
  - Found on the way and fixed: going to another chapter brought the system bars back and let the screen sleep, because the old reader closes after the new one opens.
  - 202 tests pass, analyzer clean; checked on the headless emulator.
- Released 1.4.0.
- User request: on the newest chapter the reader's Next button becomes Library, and this chapter's number next to the newest one replaces the page count under Chapters, so it is clear why. Built; rules in UI-UX.md.
  - 204 tests pass, analyzer clean. Not yet run on a phone.
- Released 1.5.0.

## 2026-12-22 / 23

- User: the app is very slow; spend a big effort on it. Measured first on a headless emulator against the real sites, with timing lines (`SHELPT`, built with `--dart-define=SHELP_TRACE=true`) and a drive script, `integration_test/perf_test.dart`. How to run both is in TECHNICAL.md, Speed.
- Causes found and fixed (details in TECHNICAL.md, Speed, and SOURCES.md):
  - Asura stopped sending other names, so every details lookup ran three searches. One now; saved details let a chapter open without any search.
  - The reader asked for the chapter list before the pages; on Asura that loaded a second chapter page first.
  - Toonily loaded each series page twice and was refused over plain HTTP before every browser load.
  - One queue per site and one in-app browser for everything: the user's pages waited behind background refreshes. Now the user's requests run beside background work, with a second in-app browser for it.
  - Reading ahead: first pages of a chapter, the next chapter at 40%, the Continue chapter's page list from the title page.
  - Asura's 1 MB home page is parsed off the screen's thread; the library lists and read marks no longer rebuild every second while reading; Discover's name comparison is remembered.
  - Found on the way: Mgeko's lists had silently broken (site change); rebuilt from the data its page now carries. A race where the in-app browser could read the previous page was fixed.
- Final measurement (fresh install, emulator; network varies by run): Asura title 7.4 to 2.5 s, chapter 1.9 to 1.0–2.2 s; Toonily title 6.2 to 3–4 s; Next chapter instant on all three sites; reopening the app shows Discover 0.3 s after the first frame; after reopening, Continue opens Asura in 1.9 s (was 9.1 s with the first version of reading ahead), Mgeko 1.3 s, Toonily 4.4 s.
- Still slow: the first picture of a chapter (Asura strips are about 1 MB each), and Toonily, which can only be read through the in-app browser.
- 212 tests pass, analyzer clean. Released 1.6.0; not yet run on the user's phone.
