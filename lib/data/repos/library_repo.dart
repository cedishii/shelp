import 'package:drift/drift.dart';

import '../../core/title_normalizer.dart';
import '../../sources/api/models.dart';
import '../db/database.dart';
import '../db/tables.dart';

/// A saved title with the source listing it can be opened from.
typedef SavedTitle = ({TitleRow title, SourceEntryRow entry});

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

  /// Sets the bookmark flag. Reading status and history are left untouched.
  Future<void> setBookmarked(int titleId, bool bookmarked) async {
    final updated =
        await (_db.update(_db.libraryEntries)
              ..where((l) => l.titleId.equals(titleId)))
            .write(LibraryEntriesCompanion(bookmarked: Value(bookmarked)));
    if (updated == 0) {
      await _db
          .into(_db.libraryEntries)
          .insert(
            LibraryEntriesCompanion.insert(
              titleId: Value(titleId),
              bookmarked: Value(bookmarked),
            ),
          );
    }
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

  /// Puts the title in one library list, or takes it out with null. The
  /// bookmark and the reading history are left untouched.
  Future<void> setStatus(int titleId, ReadingStatus? status) async {
    final now = DateTime.now();
    final values = LibraryEntriesCompanion(
      status: Value(status),
      statusChangedAt: Value(now),
      completedAt: Value(status == ReadingStatus.completed ? now : null),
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

  /// Bookmarked titles, newest first.
  Stream<List<SavedTitle>> watchBookmarks() => _watchSaved(
    _db.libraryEntries.bookmarked.equals(true),
    OrderingTerm.desc(_db.libraryEntries.addedAt),
  );

  /// Titles in one library list, most recently moved there first.
  Stream<List<SavedTitle>> watchWithStatus(ReadingStatus status) => _watchSaved(
    _db.libraryEntries.status.equalsValue(status),
    OrderingTerm.desc(_db.libraryEntries.statusChangedAt),
  );

  Stream<List<SavedTitle>> _watchSaved(
    Expression<bool> where,
    OrderingTerm order,
  ) {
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
          ])
          ..where(where)
          ..orderBy([order, OrderingTerm.asc(_db.sourceEntries.id)]);

    return query.watch().map((rows) {
      // One row per title: its first source listing.
      final byTitle = <int, SavedTitle>{};
      for (final row in rows) {
        final title = row.readTable(_db.titles);
        byTitle.putIfAbsent(
          title.id,
          () => (title: title, entry: row.readTable(_db.sourceEntries)),
        );
      }
      return byTitle.values.toList();
    });
  }
}
