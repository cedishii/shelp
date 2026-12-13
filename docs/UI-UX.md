# UI / UX

Status: **approved 2026-12-07.**

## Direction

Shelp should feel like its own product: cover-forward, dark-first, calm surfaces with one confident accent. Not a list-and-toolbar utility.

- **Covers are the interface.** Large, properly cropped covers with consistent corner radius; text sits beside or under them, never crammed on top without a scrim.
- **Dark is the primary theme.** Navy-ink surfaces in three elevation steps rather than pure black, one accent colour for selection and progress, and a light theme on warm paper from the same tokens.
- **Brand (2026-12-09).** Orange `#E2703A`, ink `#1F2430`, paper `#F4F1EA`, from the logo files in `assets/`. Text and icons on the orange are ink, not white, so they stay readable. The Discover header shows the logo; the launcher icon is adaptive (orange background, white mark, monochrome for themed icons) and the splash is the mark on orange.
- **Ambient colour from the cover** on the title page and reader chrome, so each series feels distinct.
- **One design system.** Spacing scale, radii, type scale, and a fixed set of components (cover card, section header, chip, sheet, progress bar, empty/error panel) used on every screen.
- **Motion with purpose.** Cover-to-title shared transition, sheets that follow the finger, skeleton placeholders instead of spinners. Nothing decorative that slows navigation.
- **Touch targets** at least 48dp; primary actions reachable with one thumb.

## Structure

Bottom navigation, four tabs:

| Tab | Contents |
|---|---|
| **Discover** | Continue Reading row, then sections (Trending, Popular, Latest Updates, Recently Added). Titles already in the library (any list, bookmarked or archived) are left out, together with their copies on other sites, matched by listing, name or other names; Search still finds them. One **Sources** button at the top shows the current selection and opens the source picker. Search across the selected sources |
| **Library** | Titles being read. Segments: Reading · On hold · Dropped, each with the title read most recently first. The first card in Reading carries a boxed "Recently viewed" label. Each card: cover, title, last read chapter, latest available chapter, progress bar, last update, source badge |
| **Bookmarks** | Titles saved for later or waiting for new chapters, most recently active first |
| **Archive** | Completed titles with last chapter, completion date and source. Actions: reopen, move back to Reading, remove |

How titles move between the lists (user's request, 2026-12-09):

- Starting a chapter puts the title in Reading and takes it out of Bookmarks (a completed title stays in Archive).
- Finishing the newest chapter that can be read moves the title from Reading to Bookmarks, where it waits for new chapters; the end card says so.
- When a chapter comes out that can be read, a title waiting this way goes back to Reading with a "New chapter" label, until a chapter of it is opened. Its Continue button opens the new chapter. Titles bookmarked for later or set aside part-way stay in Bookmarks.
- Reading is ordered: the title read last ("Recently viewed"), then titles with a new chapter, then the rest.
- Pulling down on Library or Bookmarks looks for new chapters at once and says what it found.
- Bookmarking a title that is in Reading moves it to Bookmarks. On hold, Dropped and Completed keep their list.
- Marking a title completed puts it in Archive and takes it out of Bookmarks.

Search shows results as you type, once the text is three characters or more and typing pauses for a moment; the keyboard's search key skips the pause. The previous results stay on screen under a thin progress bar while the next ones load. A clear button shows while there is text; it empties the field and keeps the keyboard up.

The top bar carries three buttons: a general search (across the selected sources), Profile (reading stats, backup and restore) and Settings. The source manager opens from the source picker and from Settings; it holds the priority order, primary stars, enable switches and "Add a site by URL".

A four-screen mock (Discover, Library, Title page, Reader) exists as a design canvas: https://claude.ai/artifact/KXaKBcRfV3w7Ns6Ba9K3zc. It proposed graphite surfaces with a periwinkle accent, Space Grotesk for headings and Inter for text; the fonts stayed, the colours were replaced by the brand palette above.

### Source picker

Built for a hundred or more sources, so it is a searchable sheet, not a row of chips:

- Search field at the top, focused on open.
- Quick choices: All sources, Primary only.
- Primary sources pinned first, then the rest in priority order; each row is a checkbox so several can be selected.
- The button on Discover reads "All sources", the source's name, or "3 sources".
- "Manage sources" at the bottom opens the source manager.

The same picker is reused in the chapter sheet and in search.

Pushed screens: Title page, Reader, Source catalog (browse one source), Source manager, Search results, Settings.

## Title page

- Cover, name, status, description, genres.
- Primary button: **Start** / **Resume Ch. N** (resumes at the exact position).
- Secondary: Bookmark toggle, and a library button under the cover that shows the current list (or "Add to library") and opens a sheet with Reading, On hold, Dropped, Completed and Remove from library.
- Until the reader exists, Mark as completed is shown on every title that is not completed (built 2026-12-09).
- **Mark as completed** is a visible button, not only a menu item: on the title page once the latest chapter is read, and on the end-of-chapter card of the last available chapter. It moves the title to Archive and can be undone from there.
- "Available on" row listing linked sources, with link/unlink.
- Chapter list preview that opens the chapter sheet.

## Chapter sheet

Based on the reference screenshot's functions, restyled:

- Search by chapter number or name.
- Source filter: All sources, or one source (and scan group where a source has several).
- Sort by chapter, volume or date, ascending or descending.
- Each row: chapter number and name, source, age, read state, locked marker.
- With All sources selected, the same chapter number from different sources is grouped under one row that expands.
- Toggle: **Stay on this source for previous/next**.
- Long lists scroll with a fast scrubber rather than numbered pages.

## Reader

- Full screen; one tap shows the chrome.
- Top: title, chapter, source chip (tap to switch source).
- Bottom, within reach of the thumb: Previous, Chapters (opens the chapter sheet, with this chapter and the newest one under it, like "76 - 120") and Next, each a third of the width. On the newest chapter that can be read the two numbers are equal and Next becomes Library, which goes to the Library tab; while a saved list is still being checked with the site, Next is greyed out instead. Planned: progress scrubber, reader settings.
- Settings sheet: reading mode, direction, page gap, fit, brightness, keep screen on.
- End of chapter: clear next-chapter card; if the next chapter is missing on this source, it offers other sources that have it.

## Appearance and comfort settings

- Theme: Dark, Light, or follow the system. Dark is the default. Both themes are built from the same tokens from milestone 0, so no screen is dark-only.
- Text size: a slider in Settings (roughly 85% to 130%) applied on top of the system font size. Layouts must not clip or overlap at the largest setting.
- Reader has its own settings (mode, direction, gaps, fit, brightness, keep screen on).

## States

Every screen defines four states before it is considered done: loading (skeletons), empty (what this page is for and one action), error (specific cause and one action, e.g. "Verify to continue"), and loaded.

## Open

- Palette and typeface: settled (brand palette above; Space Grotesk and Inter).
