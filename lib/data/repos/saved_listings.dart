import 'dart:convert';

import 'package:drift/drift.dart';

import '../../sources/api/models.dart';
import '../db/database.dart';

/// The details and chapter lists of titles opened before, kept on the phone
/// so a title page shows them at once while the site is asked again.
class SavedListings {
  SavedListings(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;
  bool _pruned = false;

  /// Copies not refreshed for this long are dropped.
  static const keepFor = Duration(days: 90);

  // Cache sections of their own, apart from the catalog listings.
  static const _details = 'title:';
  static const _chapters = 'chapters:';

  /// How long a copy is good for without asking the site again.
  static const detailsFresh = Duration(hours: 12);
  static const chaptersFresh = Duration(minutes: 30);

  /// With [within], only a copy no older than that.
  Future<SeriesDetails?> details(
    String sourceId,
    String key, {
    Duration? within,
  }) => _read(
    sourceId,
    '$_details$key',
    within,
    (json) => SeriesDetails.fromJson((json as Map).cast<String, Object?>()),
  );

  Future<List<ChapterInfo>?> chapters(
    String sourceId,
    String key, {
    Duration? within,
  }) => _read(
    sourceId,
    '$_chapters$key',
    within,
    (json) => [
      for (final c in json as List)
        ChapterInfo.fromJson((c as Map).cast<String, Object?>()),
    ],
  );

  Future<void> saveDetails(String sourceId, String key, SeriesDetails d) =>
      _write(sourceId, '$_details$key', d.toJson());

  Future<void> saveChapters(
    String sourceId,
    String key,
    List<ChapterInfo> chapters,
  ) => _write(sourceId, '$_chapters$key', [
    for (final c in chapters) c.toJson(),
  ]);

  /// A copy that cannot be read counts as no copy.
  Future<T?> _read<T>(
    String sourceId,
    String section,
    Duration? within,
    T Function(Object? json) decode,
  ) async {
    try {
      final row =
          await (_db.select(_db.catalogCache)..where(
                (c) =>
                    c.sourceId.equals(sourceId) &
                    c.section.equals(section) &
                    c.page.equals(1),
              ))
              .getSingleOrNull();
      if (row == null) return null;
      if (within != null && _now().difference(row.fetchedAt) >= within) {
        return null;
      }
      return decode(jsonDecode(row.payload));
    } catch (_) {
      return null;
    }
  }

  /// Saving is a convenience: failing to must not lose the site's answer.
  Future<void> _write(String sourceId, String section, Object json) async {
    try {
      await _db
          .into(_db.catalogCache)
          .insertOnConflictUpdate(
            CatalogCacheCompanion.insert(
              sourceId: sourceId,
              section: section,
              page: 1,
              payload: jsonEncode(json),
              fetchedAt: Value(_now()),
            ),
          );
      if (_pruned) return;
      _pruned = true;
      await (_db.delete(_db.catalogCache)..where(
            (c) => c.fetchedAt.isSmallerThanValue(_now().subtract(keepFor)),
          ))
          .go();
    } catch (_) {}
  }
}
