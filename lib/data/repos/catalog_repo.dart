import 'dart:convert';

import 'package:drift/drift.dart';

import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../../sources/api/source.dart';
import '../db/database.dart';
import '../net/request_lane.dart';

/// Catalog listings, cached in the database so Discover opens instantly and
/// still shows something when a source is unreachable.
class CatalogRepo {
  CatalogRepo(this._db, this._registry, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final SourceRegistry _registry;
  final DateTime Function() _now;

  /// How long a listing is good for without asking the site again. New
  /// chapters come out all day; the other lists hardly change within one.
  static Duration maxAgeOf(CatalogSection section) =>
      section == CatalogSection.latest
      ? const Duration(hours: 1)
      : const Duration(hours: 12);

  /// The first page kept from last time, however old; null without one.
  Future<Paged<SeriesSummary>?> saved(
    String sourceId,
    CatalogSection section,
  ) async {
    final row = await _row(sourceId, section, 1);
    return row == null ? null : _decode(row.payload);
  }

  Future<CatalogCacheRow?> _row(
    String sourceId,
    CatalogSection section,
    int page,
  ) =>
      (_db.select(_db.catalogCache)..where(
            (c) =>
                c.sourceId.equals(sourceId) &
                c.section.equals(section.name) &
                c.page.equals(page),
          ))
          .getSingleOrNull();

  /// Asks the site, behind anything the user opens meanwhile.
  Future<Paged<SeriesSummary>> _ask(
    Source source,
    BrowseRequest request,
  ) async {
    for (var tries = 1; ; tries++) {
      try {
        return await inBackground(() => source.browse(request));
      } on SetAside {
        // Stopped for a page the user opened; line up again behind it.
        if (tries == 4) rethrow;
      }
    }
  }

  /// One page of a section from one source.
  ///
  /// A fresh cached copy is returned without a request. A stale copy is
  /// refreshed; if the refresh fails, the stale copy is returned instead of
  /// the error.
  Future<Paged<SeriesSummary>> section(
    String sourceId,
    CatalogSection section, {
    int page = 1,
  }) async {
    final source = _registry.byId(sourceId);
    if (source == null) throw SourceNotFound(sourceId, 'Unknown source');

    final cached = await _row(sourceId, section, page);

    if (cached != null &&
        _now().difference(cached.fetchedAt) < maxAgeOf(section)) {
      return _decode(cached.payload);
    }

    try {
      final fresh = await _ask(
        source,
        BrowseRequest(section: section, page: page),
      );
      await _db
          .into(_db.catalogCache)
          .insertOnConflictUpdate(
            CatalogCacheCompanion.insert(
              sourceId: sourceId,
              section: section.name,
              page: page,
              payload: _encode(fresh),
              fetchedAt: Value(_now()),
            ),
          );
      return fresh;
    } on SourceException {
      if (cached != null) return _decode(cached.payload);
      rethrow;
    }
  }

  /// Makes the next read of every listing ask its site again. The copies
  /// stay, to show meanwhile and in case the site does not answer. Saved
  /// titles share the table and are left alone.
  Future<void> expire() =>
      (_db.update(_db.catalogCache)..where(
            (c) =>
                c.section.isIn([for (final s in CatalogSection.values) s.name]),
          ))
          .write(
            CatalogCacheCompanion(
              fetchedAt: Value(_now().subtract(const Duration(days: 1))),
            ),
          );

  static String _encode(Paged<SeriesSummary> page) => jsonEncode({
    'hasMore': page.hasMore,
    'items': [for (final item in page.items) item.toJson()],
  });

  static Paged<SeriesSummary> _decode(String payload) {
    final json = jsonDecode(payload) as Map<String, Object?>;
    return Paged(
      hasMore: json['hasMore'] == true,
      items: [
        for (final item in json['items']! as List)
          SeriesSummary.fromJson((item as Map).cast<String, Object?>()),
      ],
    );
  }
}
