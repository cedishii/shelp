# Database

Status: **approved 2026-12-07.**

SQLite through Drift, WAL mode, foreign keys on. Schema version is 2 (v2, 2026-12-11: two columns on `library_entries`); every change is a numbered Drift migration with a test.

## Tables

### `sources`
Per-source user settings, plus the definition of sources the user added by URL. Built-in source code lives in the registry.

| Column | Notes |
|---|---|
| `id` TEXT PK | stable id, e.g. `asura`; generated for user-added sites |
| `kind` | `builtin`, `template` or `user` |
| `engine`, `base_url`, `overrides` (JSON) | for template and user-added sources; NULL for built-in |
| `name` | display name |
| `enabled` BOOL | disabled sources are never contacted |
| `in_catalog` BOOL | whether it appears in Discover |
| `is_primary` BOOL | starred by the user; Discover defaults to these |
| `priority` INT | user-set order; lower is preferred |
| `last_ok_at`, `last_error` | health shown in the source manager |

### `titles`
The unified identity.

| Column | Notes |
|---|---|
| `id` INT PK | |
| `name` | display name (taken from the first linked entry, editable) |
| `normalized_name` | used for matching, indexed |
| `cover_url`, `description`, `type`, `pub_status` | best available metadata |
| `created_at` | |

### `title_aliases`
`title_id`, `alias`, `normalized_alias` (indexed). Alternative names collected from sources.

### `link_rejections`
`title_id`, `source_entry_id`, `rejected_at`. Suggested links the user declined, so they are not offered again.

### `source_entries`
One listing of a title on one source.

| Column | Notes |
|---|---|
| `id` INT PK | |
| `title_id` FK → titles | |
| `source_id` FK → sources | |
| `source_key` | the source's own id/slug; UNIQUE with `source_id` |
| `url`, `name`, `cover_url` | as the source reports them |
| `author`, `artist`, `type` | as the source reports them; used as matching evidence |
| `latest_chapter_number`, `latest_chapter_at` | for "latest available" and update badges |
| `link_origin` | `auto`, `confirmed` or `manual` |
| `details_fetched_at`, `chapters_fetched_at` | cache freshness |

### `chapters`
Always source-specific.

| Column | Notes |
|---|---|
| `id` INT PK | |
| `source_entry_id` FK | |
| `source_key` | UNIQUE with `source_entry_id` |
| `number` REAL NULL | parsed chapter number; NULL when it cannot be parsed |
| `number_text`, `name`, `volume` | exactly as shown by the source |
| `group_name` NULL | scan group, when a source hosts several |
| `uploaded_at` NULL | |
| `locked` BOOL | paid/early-access chapters are listed but not opened |
| `page_count` NULL | known after first open |

### `library_entries`
One row per title the user has touched.

| Column | Notes |
|---|---|
| `title_id` PK FK | |
| `status` NULL | `reading`, `on_hold`, `dropped`, `completed`, or NULL |
| `bookmarked` BOOL | independent of `status` |
| `preferred_source_entry_id` NULL | |
| `lock_source` BOOL | keep prev/next on the preferred source |
| `added_at`, `status_changed_at`, `completed_at` | |
| `new_chapter_at` NULL | v2. When a new chapter brought the title back to Reading; cleared when a chapter is opened or the title is moved |
| `waits_for_chapter` NULL | v2. For a bookmarked title: true = read to the end and waiting, false = set aside, NULL = not judged yet |

`status` and `bookmarked` are separate columns so a title can be bookmarked and later started without losing either fact, and changing status never touches history.

### `progress`
Current position, one row per title. Written continuously by the reader.

| Column | Notes |
|---|---|
| `title_id` PK FK | |
| `source_entry_id`, `chapter_id` | where the user actually is |
| `chapter_number` | copy, so the position survives a chapter list refresh |
| `page_index`, `page_offset` | page and fraction within that page |
| `chapter_fraction` | 0–1 through the whole chapter; used when switching sources |
| `updated_at` | drives Continue Reading order |

### `chapter_reads`
Read state that carries across sources.

| Column | Notes |
|---|---|
| `title_id` FK, `chapter_number` | PK together |
| `chapter_id`, `source_entry_id` | where it was read |
| `completed` BOOL, `last_fraction` | |
| `first_read_at`, `last_read_at` | reading history |

Chapters with no parseable number fall back to a per-chapter row keyed by `chapter_id`.

### `catalog_cache`
`source_id`, `section`, `page`, `payload` (JSON), `fetched_at`. Lets Discover open instantly and work offline.

Saved titles share the table: sections `title:<key>` and `chapters:<key>` (page 1) hold the details and chapter list of every title opened. Refreshing Discover leaves them; copies not refreshed for 90 days are dropped.

## Rules

- Deleting a library entry is a separate, confirmed action. Status changes and unlinking sources never delete `progress` or `chapter_reads`.
- Starting a chapter on a title with `status` NULL sets `status = reading`. It does not change `bookmarked`.
- Marking a title completed sets `completed_at` and keeps everything else.
- Export/import of the whole database as one file is planned (see ROADMAP.md) so the library survives a reinstall.
