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
| Series (`/comics/<slug>`) | **403**, verification required |
| Chapter (`/comics/<slug>/chapter/<n>`) | **403**, verification required |

Other facts: the old `asuracomic.net` domain redirects to `asurascans.com`; covers are on `cdn.asurascans.com`; `robots.txt` allows pages and disallows `/api/` and account areas; the site has a paid tier, so some chapters are expected to be locked.

Consequences for the design:

- Discover and search can run in HTTP mode.
- Title details, chapter lists and page lists need browser mode after the user verifies once per session.
- Background update checks for Asura can use the home/browse "latest" data only. Full chapter lists refresh when the app is open.
- Not yet known, to verify in milestone 1: how long a verification lasts, whether chapter images on the CDN load without the session, and the exact shape of the search page.

Base URL and selectors live in one file so a domain or layout change is a small fix.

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
