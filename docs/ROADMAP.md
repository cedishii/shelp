# Roadmap

Status: **approved 2026-12-07.** Each milestone ends with something usable on the phone.

| # | Milestone | Delivers |
|---|---|---|
| 0 | Foundation (**done 2026-12-07**) | Flutter scaffold, design tokens for dark and light themes, text size setting, core components, four-tab shell with empty states, Drift schema v1, `Source` interface and registry, test setup. Approved visual mock |
| 1a | Asura listings + Discover (**done 2026-12-07**) | Asura source in HTTP mode (trending, popular, latest, search, details), catalog cache, Discover with sections and source filter, search, title page, working bookmarks |
| 1b | Verification + chapters (**done 2026-12-08, confirmed on the phone 2026-12-09**) | In-app browser session and verification screen, full chapter list on the title page, chapter pages for Asura (used by the reader in milestone 2). The browser part can only be confirmed on the phone |
| 2 | Reader + progress (**built 2026-12-09, version 1.0.0; needs a phone test**) | Vertical and paged reader, preloading and caching, continuous progress saving, automatic Reading status, Continue Reading, resume at exact position |
| 3 | Library (**status part done 2026-12-09, ahead of the reader**) | Done: library button and Mark as completed on the title page, Library segments, Archive. Left for after the reader: read/unread marking, progress on cards, Continue Reading |
| 4 | Multi-source | Second source (Mgeko, **source itself done 2026-12-09**; its titles are separate from Asura's until linking is built), title linking, chapter sheet with source filter, source switching in the reader, source manager |
| 5 | Updates and polish | (Done early, 2026-12-09: sources can be switched on and off in Settings.)  Background update checks, new-chapter badges, database export/import, offline downloads |

## Decisions (2026-12-07)

1. **Bookmark is a flag, not a status.** Reading / On hold / Dropped / Completed are one status field; Bookmarked is separate, so a bookmarked title keeps its bookmark when it is started. Left to the developer's judgement by the user; can be revisited.
2. **Approved: four tabs** (Discover, Library, Bookmarks, Archive), On hold and Dropped as segments inside Library. The top bar carries a general search, a profile button and a settings button.
3. **Revised: three kinds of source** instead of compiled-in only: hand-written sources, template engines that cover many sites sharing one site template, and sites added by URL from inside the app. See SOURCES.md. Milestone 4 now includes the first template engine and add-by-URL.
4. **Exact-match automatic linking**, fuzzy matches as suggestions. Left to the developer's judgement by the user.
5. **Approved: browser-session reading for protected pages**, with verification done by the user. Locked chapters stay locked.
6. **Revised: no fixed second source.** The user marks primary sources and orders all sources by priority; the order drives defaults everywhere. Mgeko is one of the sources to add, not the only one.
7. **Approved: visual mock first.** Mock delivered and accepted 2026-12-07 (graphite + periwinkle, Space Grotesk + Inter), with one change: the source chips become a searchable source picker.
8. **Added by the user:** dark and light themes plus a text size setting from the start; a visible Mark as completed button that sends a title to Archive; title matching must handle series listed under different names (see SOURCES.md).
