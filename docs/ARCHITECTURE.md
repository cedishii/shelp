# Architecture

Status: **approved 2026-12-07.** Implementation starts with milestone 0.

## Principles

1. **Source-independent core.** Discover, library, progress and the reader only know the `Source` interface and the database. No screen imports a site-specific file.
2. **The database is the single source of truth.** Screens watch database queries. Network results are written to the database first, then the UI updates from it.
3. **Unified titles, source-specific chapters.** One title can be linked to entries on several sources. Chapters always belong to one source entry and are never merged.
4. **Progress is never lost.** Reading position is written continuously, not on exit.
5. **User-mediated access only.** If a site shows a verification challenge, the user completes it in a visible in-app browser. The app does not solve CAPTCHAs, spoof clearance, or open paid/locked chapters.

## Stack

| Concern | Choice | Why |
|---|---|---|
| Framework | Flutter (3.47, Dart 3.13 installed), Android only | Already installed and familiar |
| State | Riverpod | Compile-safe providers, easy to override in tests, works well with streams from the database |
| Database | Drift (SQLite) | The data is relational (title ↔ source entries ↔ chapters ↔ progress). Drift gives typed queries, reactive streams and versioned migrations |
| Navigation | go_router with a stateful shell | Each bottom tab keeps its own back stack and scroll position |
| HTTP | dio with a shared cookie jar | Interceptors for rate limiting, retries and challenge detection |
| HTML parsing | `html` package | Sources parse server-rendered pages |
| In-app browser | webview_flutter | Needed for the challenge flow and for sites whose pages only open in a real browser session. Chosen on 2026-12-08 over flutter_inappwebview, whose Android part did not build with the current Android Gradle plugin; webview_flutter is maintained by the Flutter team |
| Images | Disk cache via flutter_cache_manager, custom reader image widget | Control over decode size and preloading (see TECHNICAL.md) |
| Background work | workmanager | Periodic update checks, best effort |
| Settings | shared_preferences | Small key/value settings; everything else lives in Drift |

Exact package versions are pinned when the app is scaffolded.

## Layers

```
lib/
  app/            app widget, router, theme, design tokens
  core/           errors, result types, logging, utilities (title normalizer, chapter number parser)
  data/
    db/           Drift tables, DAOs, migrations
    repos/        CatalogRepo, TitleRepo, LibraryRepo, ProgressRepo, SourceRepo
    net/          dio client, cookie jar, rate limiter, web session (in-app browser)
  sources/
    api/          Source interface, models, SourceException types, registry
    asura/        first source
    <next>/       one folder per site
  features/
    discover/     home catalog, search, source filter
    title/        title page, chapter sheet, source switcher
    reader/       reader, progress tracker, preloader
    library/      Reading / On hold / Dropped
    bookmarks/
    archive/
    sources/      source manager
    settings/
```

Dependency direction: `features → data/repos → (db, sources/api)`. `sources/<site>` depends only on `sources/api` and `data/net`. Nothing depends on a specific site folder except the registry.

## Data flow

1. A screen watches a repository stream (for example "sections for the enabled sources").
2. The repository returns cached rows from the database immediately and, if they are stale, asks the relevant sources to refresh.
3. Source results are mapped to database rows and upserted. The stream emits again.
4. Errors travel as typed states (offline, challenge required, source changed) so each screen can show a specific message and action.

## How sources are provided

Mihon installs each source as a separate downloadable extension. Shelp instead has three kinds of source behind the one `Source` interface: hand-written code for sites with their own layout, template engines that serve many sites sharing a site template, and sites the user adds by URL inside the app (which run on a template engine). Source code is compiled into the app; site definitions for template and user-added sources are data in the database. The registry merges both. Sources carry a user-set priority and a primary flag that drive defaults across the app. Details in SOURCES.md.

## Unified titles

- Every source listing becomes a `source_entry`.
- A `title` is the unified identity that one or more source entries point at.
- **Automatic link:** only when the normalized title (or a known alias) matches exactly.
- **Suggested link:** fuzzy matches are shown as "Also on X?" and need a tap to confirm.
- The user can link or unlink entries manually at any time. Unlinking never deletes progress.

Details and the matching rules are in SOURCES.md.

## Progress and source switching

- Progress belongs to the title. It records which source entry and chapter it came from.
- Read state is keyed by title + chapter number, so chapters read on one source show as read on another.
- Switching source in the reader looks up the same chapter number on the target. Exactly one match: switch and restore the position as a fraction of the chapter. No match, several matches, or an unparseable number: ask the user.

## Decisions that need approval

See the list at the end of ROADMAP.md.
