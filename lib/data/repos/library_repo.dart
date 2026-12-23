import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals, setEquals;

import '../../core/title_normalizer.dart';
import '../../sources/api/models.dart';
import '../db/database.dart';
import '../db/tables.dart';

/// A saved title with the source listing it can be opened from.
///
/// [newChapter] marks a title that came back to Reading for a new chapter the
/// user has not opened yet.
typedef SavedTitle = ({TitleRow title, SourceEntryRow entry, bool newChapter});

/// The order of the Reading list: the title read last, then the ones with a
/// new chapter, then the rest. [byActivity] has the latest activity first.
List<SavedTitle> readingOrder(List<SavedTitle> byActivity) {
  final fresh = byActivity.where((s) => s.newChapter);
  final others = byActivity.where((s) => !s.newChapter);
  return [...others.take(1), ...fresh, ...others.skip(1)];
}

/// What the library already holds, to keep it out of Discover: every listing
/// of a kept title ("sourceId/key") and every name it goes by, normalized.
class KnownTitles {
  const KnownTitles({this.listings = const {}, this.names = const {}});

  final Set<String> listings;
  final Set<String> names;

  /// Whether this series is a title in the library, or a copy of one on
  /// another site.
  bool has(String sourceId, SeriesSummary series) {
    if (listings.contains('$sourceId/${series.key}')) return true;
    if (names.contains(normalizeTitle(series.name))) return true;
    return series.alternativeNames.any(
      (n) => names.contains(normalizeTitle(n)),
    );
  }
}

/// Titles the user has touched: their identity, names and library state.
class LibraryRepo {
  LibraryRepo(this._db);

  final AppDatabase _db;

  /// Makes sure this source listing is stored, and returns its title id.
  ///
  /// A listing already stored keeps its title. A new listing gets a new title;
  /// linking it to a title from another source is the matcher's job
  /// (milestone 4), never a silent side effect here.
  Future<int> ensureTitle(
    String sourceId,
    String sourceName,
    SeriesDetails details,
  ) {
    return _db.transaction(() async {
      await _db
          .into(_db.sources)
          .insert(
            SourcesCompanion.insert(id: sourceId, name: sourceName),
            mode: InsertMode.insertOrIgnore,
          );

      final existing = await _entry(sourceId, details.key);
      if (existing != null) {
        await _addAliases(existing.titleId, details);
        return existing.titleId;
      }

      final titleId = await _db
          .into(_db.titles)
          .insert(
            TitlesCompanion.insert(
              name: details.name,
              normalizedName: normalizeTitle(details.name),
              coverUrl: Value(details.coverUrl),
              description: Value(details.description),
              type: Value(details.type),
              pubStatus: Value(details.status),
            ),
          );
      await _db
          .into(_db.sourceEntries)
          .insert(
            SourceEntriesCompanion.insert(
              titleId: titleId,
              sourceId: sourceId,
              sourceKey: details.key,
              url: details.url,
              name: details.name,
              coverUrl: Value(details.coverUrl),
              author: Value(details.author),
              artist: Value(details.artist),
              type: Value(details.type),
              detailsFetchedAt: Value(DateTime.now()),
            ),
          );
      await _addAliases(titleId, details);
      return titleId;
    });
  }

  /// Stores [details] from another source as the same title as [titleId], so
  /// that library state, read marks and position carry over between them.
  ///
  /// A listing that was stored before under a different title is moved to
  /// this one. The user chose the link, so it is recorded as `manual`.
  Future<void> linkListing({
    required int titleId,
    required String sourceId,
    required String sourceName,
    required SeriesDetails details,
  }) {
    return _db.transaction(() async {
      await _db
          .into(_db.sources)
          .insert(
            SourcesCompanion.insert(id: sourceId, name: sourceName),
            mode: InsertMode.insertOrIgnore,
          );
      final existing = await _entry(sourceId, details.key);
      if (existing != null) {
        if (existing.titleId != titleId) {
          await (_db.update(
            _db.sourceEntries,
          )..where((e) => e.id.equals(existing.id))).write(
            SourceEntriesCompanion(
              titleId: Value(titleId),
              linkOrigin: const Value('manual'),
            ),
          );
        }
      } else {
        await _db
            .into(_db.sourceEntries)
            .insert(
              SourceEntriesCompanion.insert(
                titleId: titleId,
                sourceId: sourceId,
                sourceKey: details.key,
                url: details.url,
                name: details.name,
                coverUrl: Value(details.coverUrl),
                author: Value(details.author),
                artist: Value(details.artist),
                type: Value(details.type),
                linkOrigin: const Value('manual'),
                detailsFetchedAt: Value(DateTime.now()),
              ),
            );
      }
      await _addAliases(titleId, details);
    });
  }

  /// The other source listings stored as the same title as this one.
  Stream<List<SourceEntryRow>> watchLinked(String sourceId, String key) {
    final here = _db.alias(_db.sourceEntries, 'here');
    final query =
        _db.select(_db.sourceEntries).join([
          innerJoin(here, here.titleId.equalsExp(_db.sourceEntries.titleId)),
        ])..where(
          here.sourceId.equals(sourceId) &
              here.sourceKey.equals(key) &
              _db.sourceEntries.id.equalsExp(here.id).not(),
        );
    return query.watch().map(
      (rows) => [for (final r in rows) r.readTable(_db.sourceEntries)],
    );
  }

  /// Every name a source lists for the title is kept for matching.
  Future<void> _addAliases(int titleId, SeriesDetails details) async {
    final seen = <String>{};
    for (final name in [details.name, ...details.alternativeNames]) {
      final normalized = normalizeTitle(name);
      if (normalized.isEmpty || !seen.add(normalized)) continue;
      await _db
          .into(_db.titleAliases)
          .insert(
            TitleAliasesCompanion.insert(
              titleId: titleId,
              alias: name,
              normalizedAlias: normalized,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<SourceEntryRow?> _entry(String sourceId, String key) =>
      (_db.select(_db.sourceEntries)..where(
            (e) => e.sourceId.equals(sourceId) & e.sourceKey.equals(key),
          ))
          .getSingleOrNull();

  /// Whether the title behind this listing is bookmarked.
  Stream<bool> watchBookmarked(String sourceId, String key) {
    final query =
        _db.select(_db.sourceEntries).join([
          innerJoin(
            _db.libraryEntries,
            _db.libraryEntries.titleId.equalsExp(_db.sourceEntries.titleId),
          ),
        ])..where(
          _db.sourceEntries.sourceId.equals(sourceId) &
              _db.sourceEntries.sourceKey.equals(key) &
              _db.libraryEntries.bookmarked.equals(true),
        );
    return query.watch().map((rows) => rows.isNotEmpty);
  }

  /// Sets the bookmark flag.
  ///
  /// Bookmarks hold titles saved for later, so bookmarking a title that is in
  /// Reading takes it out of Reading. On hold, Dropped and Completed stay as
  /// they are, and the reading history is never touched.
  Future<void> setBookmarked(int titleId, bool bookmarked) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.libraryEntries,
      )..where((l) => l.titleId.equals(titleId))).getSingleOrNull();
      final leavesReading = bookmarked && row?.status == ReadingStatus.reading;
      final values = LibraryEntriesCompanion(
        bookmarked: Value(bookmarked),
        status: leavesReading ? const Value(null) : const Value.absent(),
        // Putting away a title whose new chapter was not opened means "not
        // now", so that chapter must not bring it back.
        waitsForChapter: Value(
          bookmarked && row?.newChapterAt != null ? false : null,
        ),
        newChapterAt: const Value(null),
        // Bookmarking counts as activity, for the order of the lists.
        statusChangedAt: bookmarked
            ? Value(DateTime.now())
            : const Value.absent(),
      );
      if (row == null) {
        await _db
            .into(_db.libraryEntries)
            .insert(values.copyWith(titleId: Value(titleId)));
      } else {
        await (_db.update(
          _db.libraryEntries,
        )..where((l) => l.titleId.equals(titleId))).write(values);
      }
    });
  }

  /// The user has read the newest chapter there is: the title waits in
  /// Bookmarks for new chapters instead of sitting in Reading. A completed
  /// title stays in Archive. Returns whether the title was moved.
  Future<bool> caughtUp(int titleId) async {
    final row = await (_db.select(
      _db.libraryEntries,
    )..where((l) => l.titleId.equals(titleId))).getSingleOrNull();
    if (row?.status == ReadingStatus.completed) return false;
    final moves =
        row?.bookmarked != true || row?.status == ReadingStatus.reading;
    if (moves) await setBookmarked(titleId, true);
    await (_db.update(_db.libraryEntries)
          ..where((l) => l.titleId.equals(titleId)))
        .write(const LibraryEntriesCompanion(waitsForChapter: Value(true)));
    return moves;
  }

  /// The reading status of the title behind this listing; null when it is
  /// not in the library.
  Stream<ReadingStatus?> watchStatus(String sourceId, String key) {
    final query =
        _db.select(_db.sourceEntries).join([
          innerJoin(
            _db.libraryEntries,
            _db.libraryEntries.titleId.equalsExp(_db.sourceEntries.titleId),
          ),
        ])..where(
          _db.sourceEntries.sourceId.equals(sourceId) &
              _db.sourceEntries.sourceKey.equals(key),
        );
    return query.watch().map(
      (rows) =>
          rows.isEmpty ? null : rows.first.readTable(_db.libraryEntries).status,
    );
  }

  /// The title's library list right now; null when it is in none.
  Future<ReadingStatus?> statusOf(int titleId) async => (await (_db.select(
    _db.libraryEntries,
  )..where((l) => l.titleId.equals(titleId))).getSingleOrNull())?.status;

  /// Puts the title in one library list, or takes it out with null.
  /// Completing a title also takes it out of Bookmarks, since a finished
  /// title waits for nothing; otherwise the bookmark is left as it is. The
  /// reading history is never touched.
  Future<void> setStatus(int titleId, ReadingStatus? status) async {
    final now = DateTime.now();
    final completed = status == ReadingStatus.completed;
    final values = LibraryEntriesCompanion(
      status: Value(status),
      statusChangedAt: Value(now),
      completedAt: Value(completed ? now : null),
      bookmarked: completed ? const Value(false) : const Value.absent(),
      newChapterAt: const Value(null),
      waitsForChapter: const Value(null),
    );
    final updated = await (_db.update(
      _db.libraryEntries,
    )..where((l) => l.titleId.equals(titleId))).write(values);
    if (updated == 0) {
      await _db
          .into(_db.libraryEntries)
          .insert(values.copyWith(titleId: Value(titleId)));
    }
  }

  /// Whether the title behind this listing has a new chapter the user has not
  /// opened yet.
  Stream<bool> watchNewChapter(String sourceId, String key) {
    final query =
        _db.select(_db.sourceEntries).join([
          innerJoin(
            _db.libraryEntries,
            _db.libraryEntries.titleId.equalsExp(_db.sourceEntries.titleId),
          ),
        ])..where(
          _db.sourceEntries.sourceId.equals(sourceId) &
              _db.sourceEntries.sourceKey.equals(key) &
              _db.libraryEntries.newChapterAt.isNotNull(),
        );
    return query.watch().map((rows) => rows.isNotEmpty);
  }

  /// Titles in any list (Reading, On hold, Dropped, Completed) or
  /// bookmarked, with all their listings and names.
  Stream<KnownTitles> watchKnown() {
    final query =
        _db.select(_db.libraryEntries).join([
          innerJoin(
            _db.titles,
            _db.titles.id.equalsExp(_db.libraryEntries.titleId),
          ),
          leftOuterJoin(
            _db.sourceEntries,
            _db.sourceEntries.titleId.equalsExp(_db.titles.id),
          ),
          leftOuterJoin(
            _db.titleAliases,
            _db.titleAliases.titleId.equalsExp(_db.titles.id),
          ),
        ])..where(
          _db.libraryEntries.status.isNotNull() |
              _db.libraryEntries.bookmarked.equals(true),
        );
    return query
        .watch()
        .map((rows) {
          final listings = <String>{};
          final names = <String>{};
          for (final row in rows) {
            names.add(row.readTable(_db.titles).normalizedName);
            final entry = row.readTableOrNull(_db.sourceEntries);
            if (entry != null) {
              listings.add('${entry.sourceId}/${entry.sourceKey}');
            }
            final alias = row.readTableOrNull(_db.titleAliases);
            if (alias != null) names.add(alias.normalizedAlias);
          }
          names.remove('');
          return KnownTitles(listings: listings, names: names);
        })
        .distinct(
          (a, b) =>
              setEquals(a.listings, b.listings) && setEquals(a.names, b.names),
        );
  }

  /// Bookmarked titles, most recently active first.
  Stream<List<SavedTitle>> watchBookmarks() =>
      _watchSaved(_db.libraryEntries.bookmarked.equals(true));

  /// Titles in one library list, most recently active first: the one read
  /// last is at the top.
  Stream<List<SavedTitle>> watchWithStatus(ReadingStatus status) =>
      _watchSaved(_db.libraryEntries.status.equalsValue(status));

  Stream<List<SavedTitle>> _watchSaved(Expression<bool> where) {
    final query =
        _db.select(_db.libraryEntries).join([
            innerJoin(
              _db.titles,
              _db.titles.id.equalsExp(_db.libraryEntries.titleId),
            ),
            innerJoin(
              _db.sourceEntries,
              _db.sourceEntries.titleId.equalsExp(_db.titles.id),
            ),
            leftOuterJoin(
              _db.progress,
              _db.progress.titleId.equalsExp(_db.titles.id),
            ),
          ])
          ..where(where)
          ..orderBy([OrderingTerm.asc(_db.sourceEntries.id)]);

    return query
        .watch()
        .map((rows) {
          // One row per title: the listing it was last read on, or else its
          // first one.
          final byTitle = <int, SavedTitle>{};
          final lastActive = <int, DateTime>{};
          for (final row in rows) {
            final title = row.readTable(_db.titles);
            final entry = row.readTable(_db.sourceEntries);
            final progress = row.readTableOrNull(_db.progress);
            if (byTitle.containsKey(title.id) &&
                progress?.sourceEntryId != entry.id) {
              continue;
            }
            final library = row.readTable(_db.libraryEntries);
            byTitle[title.id] = (
              title: title,
              entry: entry,
              newChapter: library.newChapterAt != null,
            );
            final read = progress?.updatedAt;
            lastActive[title.id] = [
              library.addedAt,
              ?library.statusChangedAt,
              ?read,
            ].reduce((a, b) => a.isAfter(b) ? a : b);
          }
          return byTitle.values.toList()..sort(
            (a, b) =>
                lastActive[b.title.id]!.compareTo(lastActive[a.title.id]!),
          );
          // The saved place changes every second while reading; the list only
          // when its titles or their order do.
        })
        .distinct(listEquals);
  }
}
