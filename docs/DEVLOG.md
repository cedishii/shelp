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
- **Next:** milestone 0.
