import 'dart:convert';

import 'package:drift/drift.dart';

import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../db/database.dart';

/// Catalog listings, cached in the database so Discover opens instantly and
/// still shows something when a source is unreachable.
class CatalogRepo {
  CatalogRepo(
    this._db,
    this._registry, {
    this.maxAge = const Duration(minutes: 15),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final SourceRegistry _registry;
  final Duration maxAge;
  final DateTime Function() _now;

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

    final cached =
        await (_db.select(_db.catalogCache)..where(
              (c) =>
                  c.sourceId.equals(sourceId) &
                  c.section.equals(section.name) &
                  c.page.equals(page),
            ))
            .getSingleOrNull();

    if (cached != null && _now().difference(cached.fetchedAt) < maxAge) {
      return _decode(cached.payload);
    }

    try {
      final fresh = await source.browse(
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

  /// Forgets every cached listing, so the next read asks the sources again.
  /// Saved titles share the table and stay.
  Future<void> clear() =>
      (_db.delete(_db.catalogCache)..where(
            (c) =>
                c.section.isIn([for (final s in CatalogSection.values) s.name]),
          ))
          .go();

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
