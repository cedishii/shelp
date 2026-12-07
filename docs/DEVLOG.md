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
- **Next:** install the debug APK on the phone for a first look, then milestone 1 (Asura source, verification flow, Discover, title page).
