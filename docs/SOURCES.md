# Source integration

Status: **approved 2026-12-07.**

## The interface

Every site implements one Dart interface. The core never sees HTML.

```dart
abstract interface class Source {
  SourceInfo get info;                 // id, name, baseUrl, language, capabilities

  Future<Paged<SeriesSummary>> browse(BrowseRequest request);   // section + page + filters
  Future<Paged<SeriesSummary>> search(String query, int page);
  Future<SeriesDetails> details(String seriesKey);
  Future<List<ChapterInfo>> chapters(String seriesKey);
  Future<List<PageImage>> pages(String chapterKey);
}
```

- `SourceInfo.capabilities` says which sections (popular, latest, trending, recently added), filters and sort orders the site supports, so the UI only offers what exists.
- `PageImage` carries the URL plus any headers the image host requires.
- A source receives a `SourceContext` (HTTP client, web session, rate limiter). It never creates its own network objects.

## Kinds of source

All three implement the same `Source` interface, so the core cannot tell them apart.

| Kind | What it is | Adding one |
|---|---|---|
| **Hand-written** | Code for one site with its own layout (Asura) | New app build |
| **Template engine** | One implementation of a site template that many reader sites share. Each site is just a base URL plus small overrides | New engine: app build. New site on an existing engine: in the app, no build |
| **Added by URL** | The user pastes a site address in the source manager. The app fetches the home page, detects which known template it uses, runs a test (browse, one title, one chapter) and saves it as a source if the test passes | In the app |

Limits, stated plainly:

- Add-by-URL only works for sites built on a template the app already has an engine for. A site with a unique layout needs a hand-written source.
- There is no automatic scraper that understands any arbitrary site reliably, and the app does not crawl the web to find sites. "Discovering" a site means the user enters its address (or picks from a list kept in the app).
- A possible later step for unique sites is a guided setup where the user taps the title list, a title, the chapter list and a page image in the in-app browser and the app records the selectors. Not scheduled.

User-added sources are stored in the `sources` table (kind, base URL, engine, overrides) and can be removed at any time.

## Priority and primary sources

- The source manager shows every source in one draggable list. The order is the priority.
- Sources can be starred as **primary**. Discover defaults to primary sources; "All sources" includes the rest.
- Priority decides: the default source when opening a title that exists on several, the order of sources in the chapter sheet and on the title page, which source is tried next when the current one lacks a chapter, and the order of results when the same title appears from several sources.
- A per-title preferred source always overrides the global order.

## Errors

Sources throw typed `SourceException`s, and screens react to the type:

| Type | Meaning | What the user sees |
|---|---|---|
| `ChallengeRequired` | the site wants a browser verification | "Verify to continue" opens the in-app browser |
| `ChapterLocked` | paid or early-access chapter | shown as locked; not opened |
| `SourceChanged` | the page no longer parses | "This source needs an update", with the failing step logged |
| `RateLimited`, `Offline`, `NotFound` | as named | retry or cached content |

## Access policy

- Requests go out at a polite, rate-limited pace with a normal browser user agent.
- Paths the site disallows for crawlers (for example `/api/` on Asura) are not used.
- When a site presents a verification challenge, shelp opens the page in a visible in-app browser, the user completes it, and the app continues inside that same browser session. Shelp does not solve challenges, forge clearance or rotate identities to avoid them.
- Locked or paid chapters are listed as locked and are not fetched.

### Two fetch modes

1. **HTTP mode**: plain dio request, parse the HTML. Fast, works in the background.
2. **Browser mode**: load the page in the in-app browser session and read the rendered document. Slower, foreground only, but it is the same session the user verified.

Each source declares, per page type, which mode to try. A source falls back from HTTP to browser mode when it gets `ChallengeRequired`.

## Asura Scans (first source)

Observed on 2026-12-07 with plain HTTP requests:

| Page | Result |
|---|---|
| Home (`/`) | 200. Server-rendered (Astro). Contains latest updates, carousel and series links |
| Browse (`/browse?page=N`) | 200. Has type and order filters |
| Series (`/comics/<slug>`) | **403** to plain HTTP; not needed |
| Chapter (`/comics/<slug>/chapter/<n>`) | **403** to plain HTTP; read through the browser session |

Other facts: the old `asuracomic.net` domain redirects to `asurascans.com`; covers are on `cdn.asurascans.com`; `robots.txt` allows pages and disallows `/api/` and account areas; the site has a paid tier, so some chapters are expected to be locked.

**How the listing pages carry their data.** The site is built with Astro. Each interactive component is an `<astro-island>` element whose `props` attribute holds that component's data as JSON, with every value written as a `[type, value]` pair (0 = value or object, 1 = list). The source reads this data instead of scraping the visible HTML; `lib/sources/asura/astro_props.dart` decodes it.

| What | Where | Notes |
|---|---|---|
| Latest | `/browse?sort=update&page=N`, component `BrowseFilters`, key `initialSeries` | 20 per page; `initialCurrentPage` and `initialTotalPages` give paging |
| Popular | `/browse?sort=popular&page=N` | the parameter is `sort`; `order` only changes direction |
| Search | `/browse?search=<words>&page=N` | `q` works too; matches words of the name |
| Trending | `/`, component `TrendingSection` | two blocks: comics and novels. Novels are skipped. Thinner records than browse |
| Also on the home page | `LatestUpdates` (chapter feed), `PopularSidebar` | not used yet |

A browse record carries: `slug`, `title`, `alt_titles`, `description` (HTML), `cover`, `status`, `type`, `author`, `artist`, `chapter_count`, `last_chapter_at`, `public_url`, `genres`, and `latest_chapters` (three newest, each with `number`, `is_premium`, `early_access_until`, `published_at`).

Decisions that follow from this:

- **The series key is `slug`**, not the path. `public_url` ends in a suffix that was identical for every series on the day it was observed, so it is treated as changeable and only used to build the link.
- **Details work in HTTP mode.** A browse record already has everything the title page needs, so `details()` answers from records seen in listings, and otherwise searches the browse page with the slug's words. No verification is needed to open a title page.
- **Changed by December 2026: records no longer carry `alt_titles`.** A full record (browse, search) is now told from the home page's thin one by its `description`. Before this was noticed, every details lookup ran all three searches (about 5 s); one search that finds the series is now enough.
- **Details kept on the phone are handed back to the source** (`RemembersSeries`), so after a restart a chapter page opens at the series' stored address without a search first.
- **Alternative names, author, artist and type come with every listing**, which is what cross-source title matching needs.
- **Locked chapters:** a chapter is locked when `is_premium` is true or `early_access_until` is in the future. Locked chapters are shown with a lock and never opened.
- **Chapter pages carry everything about chapters** (studied 2026-12-08 from two chapter pages the user saved from a desktop browser; saved pages live in `samples/`, which is not committed). The page has one `ChapterReader` component whose props hold:
  - `pages`: the images in order, each with `url`, `width` and `height`. All on `cdn.asurascans.com`.
  - `chapterList`: every chapter of the series, newest first, each with `number`, `slug`, `is_premium`. Its dates are placeholders (year 1) and are ignored.
  - `isLocked`, `isPremium`, `unlockTime` for the chapter itself, plus `prevChapter` and `nextChapter`.
- **So the series page is never needed.** `chapters()` opens one chapter page and reads `chapterList`: the newest free chapter named in the listing, else chapter 1, else chapter 0. The list is kept in memory, and reading any chapter refreshes it for free.
- **Chapter key** is the chapter number as the site writes it in the address (`116`, `39.5`). Decimal addresses are assumed, not yet seen.
- **Locked chapters.** A chapter is locked when the list marks it premium, or the listing shows it still in early access. `pages()` refuses a chapter known to be locked without making a request, and also refuses when the page itself reports `isLocked`. Dates for the newest chapters come from the listing.
- **Images** are requested with the site as referer, as a browser would. Sizes are passed to the reader so it can lay pages out before they load. Pages are very tall strips: 15,000 to 16,400 px in the samples. The reader draws each as one image (see TECHNICAL.md); slicing is the fallback if that proves blurry or heavy on the phone.
- Background update checks can use the latest listing only.
- Check a saved chapter page against the parser with `dart run tool/asura_samples.dart <slug> <file>`.

### Browser session (built 2026-12-08)

- `SourceBrowser.getPage` loads a page in an off-screen web view and returns its HTML. Since 2026-12-22 there are two web views: one for pages the user waits for and one for background work, each loading one page at a time, so a page the user opens never waits behind a background one. Loads from the same site are spaced 300 ms apart for the user's pages and 900 ms for background work. 30 s timeout (15 s in the background).
- A page is read only after the new page has started loading; before that the web view still holds the page before, which was once read in its place.
- If the loaded page is a verification page (recognised by its title or its challenge scripts), the browser waits up to 8 s, because some checks finish by themselves in any normal browser. If it is still there, it throws `ChallengeRequired` with the page address.
- The title page then shows "Open verification". That opens the same address in a visible web view; the user completes the check; the screen closes when the real page appears (or on Done) and the chapter list is asked for again. Both web views share cookies.
- Nothing solves, skips or imitates a check. Without a browser (the command-line check) chapter requests throw `ChallengeRequired` without a request.

Not yet confirmed on a phone: that the off-screen web view loads chapter pages, whether Asura shows a check to it at all, how long a passed check lasts, and that the page HTML still carries the component props after the page's scripts have run.

## Mgeko (second source, built 2026-12-09)

`www.mgeko.cc`. Its `robots.txt` allows everything. Every page is plain server-rendered HTML that loads over HTTP, so the source needs no browser session and no verification.

| Page | Address | What is read |
|---|---|---|
| Latest | `/jumbo/manga/` | since December 2026 the page is filled by its script from JSON in `<script id="updates-data">`: `books` (about 180 latest updates: `slug`, `title`, `kind`, `cover`, `ch`), `hot` (ids of books), `new` |
| Popular | `/jumbo/manga/` | `hot` from the same JSON; the page is read once for both lists |
| Trending | `/jumbo/manga/trending/` | JSON the page's script fetches: the most viewed `books` of the last half hour |
| Search | `/search/?search=<words>` | `li.novel-item`: link, name, cover, author, newest chapter |
| Series | `/manga/<slug>/` | name, other names, author, cover, status, genres, summary |
| Chapters | `/manga/<slug>/all-chapters/` | `ul.chapter-list li a`: reader link, label, date |
| Reader | `/reader/en/<chapter-slug>/` | `#chapter-reader img`, in order, on `imgsrv5.com` |

Decisions:

- **Series key** is the slug in the address. **Chapter key** is the reader slug.
- **Chapter labels** look like `85-eng-li`, `191-2-eng-li` (191.2), `73-s2-start-eng-li`. The number is the leading digits, plus a decimal part only when it is followed by a dash or the end. A label with no leading number stays unnumbered.
- **Other names** are split on `;`, `|` and ` / ` only, never on commas (names contain them). The site's filler word "Updating" is dropped, for names and authors alike.
- The **kind** (manhwa, manhua, manga) is filed among the genres and is moved out to `type`.
- The **summary** has a stock sentence in front of it; everything up to "The Summary is" is cut.
- **Dates** are written like `Dec. 6, 2026, 7:55 a.m.`, without a time zone, and are kept as written.
- No chapters are locked on this site. Page sizes are not stated.
- Each list is one long page; there is no second page.
- Found 2026-12-22: the old list markup (`ul.novel-list.chapters`, the `.swiper-slide` strip) is gone, which had left Mgeko out of Discover. Search, series, chapters and reader pages were unchanged.
- Live check: `dart run tool/source_check.dart mgeko`.

## Madara template engine and Toonily (built 2026-12-09)

`MadaraSource` is the first template engine: one implementation for every site built on the Madara WordPress theme. A site is a `MadaraSite` record (id, name, address, listing folder, series folder, whether search may be used). Adding another Madara site is one record, once its pages have been checked.

| Page | Address | What is read |
|---|---|---|
| Listings | `/<list>/?m_orderby=trending|views|latest|new-manga`, `/<list>/page/N/` | `.page-item-detail`: link, name, cover, newest chapter and its date |
| Search | `/?s=<words>&post_type=wp-manga` | `.c-tabs-item__content` |
| Series | `/<series>/<slug>/` | heading, facts rows (other names, writers, artists, genres, status, type), summary, and the chapter list `li.wp-manga-chapter` |
| Chapter | `/<series>/<slug>/<chapter>/` | `.reading-content img` |

- Chapters marked `premium-block` are locked. Dates are read as "Mar 6, 26" or "March 6, 2026"; relative dates are left empty.
- Sites that load the chapter list with a separate request are reported as not covered yet.
- **HTTP first, browser when asked.** If plain HTTP gets a verification page, the engine switches to the browser session for that site and stays there. A site known to refuse plain HTTP is marked `browserOnly` (Toonily) and goes to the browser at once, instead of being refused on every app start.
- **A page read in the last two minutes is reused**: details and the chapter list come from the same series page, which is loaded once for both.

**Toonily** (`toonily.com`): listing folder `webtoons`, series folder `serie`. Its `robots.txt` disallows the search pages, so search is off for it. The app's plain connection is given a verification page, so in practice Toonily is read through the browser session. Parsing was checked against copies of its pages (18 titles per listing, 145 chapters, 10 pages); it has **not** been run on a phone.

## Vortex Scans and ManhuaTop (built 2026-12-09)

Both load over plain HTTP. Each site's `robots.txt` closes its `/api/` to automated clients, so none of them is read through its API. Everything comes from the ordinary pages a browser receives. `lib/sources/common/embedded_data.dart` reads the data that framework-rendered pages embed for their own scripts (Next.js flight chunks, JavaScript object literals).

**Vortex Scans** (`vortexscans.org`, id `vortex`)

| Page | Address | What is read |
|---|---|---|
| Listings | `/series?page=N` (latest), `?sortBy=popular` | `initialPosts` objects: slug, title, cover, type, status, newest chapter. Novels are skipped. |
| Search | `/series?searchTerm=<words>&page=N` | same |
| Series | `/series/<slug>` | the post object (title, description, other names, artist, type, status) and the `initialChapters` array (number, title, date, `isLocked`, `isPermanentlyLocked`) |
| Chapter | `/series/<slug>/<chapter-slug>` | page objects `{url, order, width, height}` |

Coin chapters are locked. Checked live: 36 titles per page, 322 chapters on a long series, 84 sized pages. The series data also carries MangaUpdates and MangaBaka ids, for tracker links later. Genres are not read yet.

**ManhuaTop** (`manhuatop.org`, id `manhuatop`)

| Page | Address | What is read |
|---|---|---|
| Listings | `/series/?sort=trending-week|views|latest_update`, `/series/page/N/?sort=…` | `li.manga-card-main` (skipping the `route-loading-card` placeholders): link, name, cover, type, newest chapter |
| Search | `/search/<words>/?page=N` | same |
| Series | `/manhua/<slug>/` | `h1#manga-title`, `.alternative-title`, `.status-badge`, the facts list (author, artist, type, genre), `.rich-content.synopsis` |
| Chapters | `/manhua/<slug>/?tab=chapters&chapter_page=N` | `article.chapter-item`, 50 per page, followed until there is no next page |
| Chapter | `/manhua/<slug>/<chapter>/` | `figure.reader-image img` |

The site's reader sends no Referer for images, so shelp sends none either. Checked live: 24 titles per page, 103 pages in a chapter.

## Mist Scans (built 2026-12-09, from saved pages)

Every page of `mistscans.org` answers plain requests with a verification page (HTTP 403), so the source reads only through the browser session, where the user completes the check once. It was written from pages the user saved in a browser (listing, series, two chapters).

| Page | Address | What is read |
|---|---|---|
| Listing | `/recently-updated?page=N` | `article.ru-card`: name and link (`.ru-title a`), cover (`img[data-src]`), newest chapter (`.ru-row[data-ch-label]`) |
| Series | `/<slug>` | the `Book` entry of the page's structured data (name, description, author, genres, cover) and the Status and Type facts |
| Chapters | `/<slug>` again, read once `#chapters-list` holds chapter links | links `/<slug>-chapter-<n>`; locked when `data-ch-locked="1"` or the row is marked paid |
| Chapter | `/<slug>-chapter-<n>` | `script#chapter-offline-data`: `pages` (image list), `locked`, `coins` |

- The chapter list is filled in by the site's own script after the page loads. `SourceBrowser.getPage` therefore has a `waitFor` option: the page is read once an element matching a CSS selector appears, or after 10 seconds. The site's script does the loading, as in any browser.
- Search is off: its results are drawn by script and have not been studied. "Read on another site" reaches it by its series address instead.
- Listing, details and pages were checked against the saved copies. **The chapter list could not be**, because a saved page holds the list's placeholder, not the list. It is first seen working, or not, on the phone.

## Sites found through MangaUpdates (checked 2026-12-09)

MangaUpdates' public API lists scanlation groups with their websites. Searching it by common words in group names gave 99 group websites outside MangaDex and social media. Each home page was fetched once to see what it is built on:

- **Madara** (the engine Toonily uses): asmotoon.com, gdscans.com, gourmetsupremacy.com (verification), hunlightcomics.com, lovesjane.gt.tc, madarascans.net, mangasushi.org, manhuanext.com, manhuaplus.com.
  - **ManhuaPlus added** as a `MadaraSite` record. Live check passed on every part: 12 titles per listing, search, 248 chapters, pages.
  - manhuanext.com, gdscans.com, lovesjane.gt.tc and mangasushi.org load the chapter list with a separate request (the theme's `ajax/chapters/`). The engine does not make that request yet; adding it would open these four.
  - asmotoon.com and madarascans.net use non-standard listings; hunlightcomics.com shows no chapter list in the page. Not added.
- **MangaReader theme** (another WordPress theme common among scanlators): athreascans.com, evascans.org, rokaricomics.com, springtoons.com, violetscans.com. A second template engine would cover them.
- **The platform DivaScans runs on** (desirescans.com, kaynscans.com, valirscans.com and similar): left out for the same reason as DivaScans.
- The rest are custom sites, Next.js sites (flamecomics.com, omegascans.org, templescan.net and others), sites behind verification, or sites that did not answer. Each would need its own source.

## Other sites asked about (checked 2026-12-09, not added)

| Site | What was found |
|---|---|
| divascans.org | **Built, then removed the same day.** Its data is easy to read, but a survey of 14 popular series found 6% of chapters paid and 16 of 42 sampled free chapters scrambled for the site's own reader (tiles, strips, fragments, encryption). Scrambling covers roughly the newer half of each series. Nothing in the chapter list predicts it, so those chapters cannot be left out in advance. Rebuilding scrambled pages would defeat a protection the site chose, so it is not done. With about half of every series unreadable, including the newest chapters, the user's rule applied: remove it. |
| mangaplus.shueisha.co.jp | Official Shueisha service. Its data service answers automated clients with "You have been banned from MANGA Plus by SHUEISHA due to a possible violation of our Terms of Service", and its page images are encrypted for its own reader. Not a source. The official MANGA Plus app is the way to read it. |
| comick.dev | A tracker. Its pages state that it "is not a reading platform and does not host or provide links to" chapters. There is no list of reading sites to take from it. |

## Tracker links (noted 2026-12-09)

comix.to shows links to AniList, MyAnimeList, MangaUpdates and MangaBaka for each series. Vortex Scans publishes MangaUpdates and MangaBaka ids; the other sources added so far do not. When a source does, the ids are a strong signal that two listings are the same series, and will be stored for title matching (milestone 4) and shown on the title page.

## comix.to (studied 2026-12-09, not added)

The home page and series pages embed their data, including other names and links to AniList, MyAnimeList and MangaUpdates. But the chapter list, search results and page images come from a data service that the site guards on purpose: the code that calls it is obfuscated, runs inside a script virtual machine, and attaches signals about whether a person is interacting with the page.

Reading that service from shelp would mean imitating those signals, which is working around an access control. That is against the access policy above, so comix.to is **not added as a source**. An honest alternative, if wanted: list its titles in Discover and open the site's own reader in the in-app browser, without progress tracking inside shelp.

## Matching titles across sources

The same series is often listed under different names: a translated name on one site, a romanized one on another, a shortened or renamed one on a third. Matching therefore never relies on the display name alone, and a wrong merge is treated as worse than a missed one.

**Names collected per title.** Every source entry contributes its display name and every alternative name the site lists (most sites show an "alternative titles" field with native, romanized and English names). All of them are stored in `title_aliases`. A title's alias set grows with each source linked to it, which makes later matches easier.

**Normalization.** Lowercase; strip punctuation, diacritics and extra spaces; drop a leading article; unify common variants ("&" and "and", digits and number words, "season 2" and "s2"); remove edition tags such as "(Remake)" or "[Official]" from the comparison form while keeping the original text.

**Evidence.** Candidates are scored on several signals, not just the name:

| Signal | Use |
|---|---|
| Any normalized name or alias equal to any of the other's | strongest |
| Name similarity (token overlap and edit distance) across all alias pairs | strong |
| Author / artist equal after normalization | strong when both sites give it |
| Type (manhwa, manhua, manga) and publication status | must not contradict |
| Chapter counts and first-chapter dates roughly compatible | supporting |
| Cover image similarity (perceptual hash) | supporting; added later if needed |

**Decision.**

| Situation | Action |
|---|---|
| An exact alias match and no contradicting signal | link automatically (`link_origin = auto`), shown with an "auto-linked" mark and one-tap undo |
| Exact alias match but a signal contradicts (different author or type) | suggestion only |
| Similar name with supporting signals | suggestion: "Also on X as *other name*?" with both covers side by side |
| Weak or no evidence | new title |

**User control.**

- Link, unlink and re-link from the title page at any time; unlinking never deletes progress.
- "Find on other sources" searches every enabled source using each known alias, so a differently named listing can still be found, and lets the user type their own search.
- A rejected suggestion is remembered and not offered again.
- A manually confirmed link also records the other name as an alias.

Matching logic is pure Dart with its own test suite of real-world naming cases (renames, romanizations, subtitles, season tags, near-identical names of different series).

## Matching chapters when switching source

Chapters are matched by parsed chapter number only.

| Target source has | Action |
|---|---|
| exactly one chapter with that number | switch, restore position by chapter fraction |
| none | say so and offer the nearest chapters |
| several (parts, multiple groups) or the number is unparseable | ask which one |

## Adding a source

1. Create `lib/sources/<id>/` implementing `Source`.
2. Save sample pages under `test/fixtures/<id>/` and write parser tests against them.
3. Register it in the registry.
4. Add a section to this file with the observed behaviour and date.
