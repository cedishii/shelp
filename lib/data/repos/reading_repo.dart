import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show setEquals;

import '../../core/chapter_number.dart';
import '../../sources/api/models.dart';
import '../db/database.dart';
import '../db/tables.dart';

/// Where the user is in a title.
/// The position belongs to the title, whichever linked source it was read
/// on; [sourceId] and [seriesKey] say which one.
typedef ReadingPosition = ({
  String sourceId,
  String seriesKey,
  String chapterKey,
  double? chapterNumber,
  String chapterLabel,
  int pageIndex,

  /// How far into that page, from 0 (its top) to 1 (its bottom).
  double pageOffset,
  DateTime updatedAt,
});

/// The key a chapter is remembered as read by. It is the chapter number when
/// there is one, so the same chapter counts as read on every source.
String readKeyOf(ChapterInfo chapter) => chapter.number != null
    ? 'n:${formatChapterNumber(chapter.number!)}'
    : 'k:${chapter.key}';

/// Reading progress: the current position and which chapters are read.
///
/// Every method takes the source listing the user is reading from. The
/// listing must already be stored (see `LibraryRepo.ensureTitle`).
class ReadingRepo {
  ReadingRepo(this._db);

  final AppDatabase _db;

  Future<SourceEntryRow?> _entry(String sourceId, String seriesKey) =>
      (_db.select(_db.sourceEntries)..where(
            (e) => e.sourceId.equals(sourceId) & e.sourceKey.equals(seriesKey),
          ))
          .getSingleOrNull();

  Future<int> _chapterId(int entryId, ChapterInfo chapter) async {
    final existing =
        await (_db.select(_db.chapters)..where(
              (c) =>
                  c.sourceEntryId.equals(entryId) &
                  c.sourceKey.equals(chapter.key),
            ))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    return _db
        .into(_db.chapters)
        .insert(
          ChaptersCompanion.insert(
            sourceEntryId: entryId,
            sourceKey: chapter.key,
            numberText: chapter.numberText,
            number: Value(chapter.number),
            name: Value(chapter.name),
            uploadedAt: Value(chapter.uploadedAt),
            locked: Value(chapter.locked),
          ),
        );
  }

  /// Starting to read puts a title in Reading, unless it is already there or
  /// was completed (re-reading a finished title leaves it in Archive). A
  /// title moved into Reading leaves Bookmarks, which hold what waits.
  Future<void> startReading(String sourceId, String seriesKey) async {
    final entry = await _entry(sourceId, seriesKey);
    if (entry == null) return;
    final row = await (_db.select(
      _db.libraryEntries,
    )..where((l) => l.titleId.equals(entry.titleId))).getSingleOrNull();
    if (row?.newChapterAt != null) {
      // Opening a chapter is what the "New chapter" mark was for.
      await (_db.update(_db.libraryEntries)
            ..where((l) => l.titleId.equals(entry.titleId)))
          .write(const LibraryEntriesCompanion(newChapterAt: Value(null)));
    }
    if (row?.status == ReadingStatus.reading ||
        row?.status == ReadingStatus.completed) {
      return;
    }
    final values = LibraryEntriesCompanion(
      status: const Value(ReadingStatus.reading),
      statusChangedAt: Value(DateTime.now()),
      bookmarked: const Value(false),
      waitsForChapter: const Value(null),
    );
    if (row == null) {
      await _db
          .into(_db.libraryEntries)
          .insert(values.copyWith(titleId: Value(entry.titleId)));
    } else {
      await (_db.update(
        _db.libraryEntries,
      )..where((l) => l.titleId.equals(entry.titleId))).write(values);
    }
  }

  /// Records where the user is. Called often while reading.
  Future<void> savePosition({
    required String sourceId,
    required String seriesKey,
    required ChapterInfo chapter,
    required int pageIndex,
    required double pageOffset,
    required int pageCount,
  }) async {
    final entry = await _entry(sourceId, seriesKey);
    if (entry == null) return;
    final now = DateTime.now();
    final offset = pageOffset.clamp(0.0, 1.0);
    final fraction = pageCount <= 0
        ? 0.0
        : ((pageIndex + offset) / pageCount).clamp(0.0, 1.0);

    await _db.transaction(() async {
      final chapterId = await _chapterId(entry.id, chapter);
      await _db
          .into(_db.progress)
          .insertOnConflictUpdate(
            ProgressCompanion.insert(
              titleId: Value(entry.titleId),
              sourceEntryId: entry.id,
              chapterId: chapterId,
              chapterNumber: Value(chapter.number),
              pageIndex: Value(pageIndex),
              pageOffset: Value(offset),
              chapterFraction: Value(fraction),
              updatedAt: Value(now),
            ),
          );

      final key = readKeyOf(chapter);
      final updated =
          await (_db.update(_db.chapterReads)..where(
                (r) => r.titleId.equals(entry.titleId) & r.readKey.equals(key),
              ))
              .write(
                ChapterReadsCompanion(
                  lastFraction: Value(fraction),
                  lastReadAt: Value(now),
                ),
              );
      if (updated == 0) {
        await _db
            .into(_db.chapterReads)
            .insert(
              ChapterReadsCompanion.insert(
                titleId: entry.titleId,
                readKey: key,
                chapterId: Value(chapterId),
                sourceEntryId: Value(entry.id),
                lastFraction: Value(fraction),
              ),
            );
      }
    });
  }

  /// Marks a chapter as read (or unread again).
  Future<void> setRead(
    String sourceId,
    String seriesKey,
    ChapterInfo chapter, {
    bool read = true,
  }) async {
    final entry = await _entry(sourceId, seriesKey);
    if (entry == null) return;
    final key = readKeyOf(chapter);
    final updated =
        await (_db.update(_db.chapterReads)..where(
              (r) => r.titleId.equals(entry.titleId) & r.readKey.equals(key),
            ))
            .write(ChapterReadsCompanion(completed: Value(read)));
    if (updated == 0 && read) {
      await _db
          .into(_db.chapterReads)
          .insert(
            ChapterReadsCompanion.insert(
              titleId: entry.titleId,
              readKey: key,
              sourceEntryId: Value(entry.id),
              completed: const Value(true),
              lastFraction: const Value(1),
            ),
          );
    }
  }

  /// The read keys (see [readKeyOf]) of the chapters finished in this title.
  Stream<Set<String>> watchReadKeys(String sourceId, String seriesKey) {
    final query =
        _db.select(_db.chapterReads).join([
          innerJoin(
            _db.sourceEntries,
            _db.sourceEntries.titleId.equalsExp(_db.chapterReads.titleId),
          ),
        ])..where(
          _db.sourceEntries.sourceId.equals(sourceId) &
              _db.sourceEntries.sourceKey.equals(seriesKey) &
              _db.chapterReads.completed.equals(true),
        );
    return query
        .watch()
        .map(
          (rows) => {
            for (final r in rows) r.readTable(_db.chapterReads).readKey,
          },
          // Saving the place touches this table every second while reading; the
          // set itself changes only when a chapter is finished.
        )
        .distinct(setEquals);
  }

  /// Where the user stopped in this title, on this listing or on any listing
  /// linked to it.
  Stream<ReadingPosition?> watchPosition(String sourceId, String seriesKey) =>
      _positionQuery(sourceId, seriesKey).watch().map(_toPosition);

  Future<ReadingPosition?> position(String sourceId, String seriesKey) async =>
      _toPosition(await _positionQuery(sourceId, seriesKey).get());

  JoinedSelectStatement<HasResultSet, dynamic> _positionQuery(
    String sourceId,
    String seriesKey,
  ) {
    final here = _db.alias(_db.sourceEntries, 'here');
    return _db.select(_db.progress).join(
      [
        innerJoin(here, here.titleId.equalsExp(_db.progress.titleId)),
        innerJoin(
          _db.sourceEntries,
          _db.sourceEntries.id.equalsExp(_db.progress.sourceEntryId),
        ),
        innerJoin(
          _db.chapters,
          _db.chapters.id.equalsExp(_db.progress.chapterId),
        ),
      ],
    )..where(here.sourceId.equals(sourceId) & here.sourceKey.equals(seriesKey));
  }

  ReadingPosition? _toPosition(List<TypedResult> rows) {
    if (rows.isEmpty) return null;
    final p = rows.first.readTable(_db.progress);
    final c = rows.first.readTable(_db.chapters);
    final e = rows.first.readTable(_db.sourceEntries);
    return (
      sourceId: e.sourceId,
      seriesKey: e.sourceKey,
      chapterKey: c.sourceKey,
      chapterNumber: c.number,
      chapterLabel: c.numberText,
      pageIndex: p.pageIndex,
      pageOffset: p.pageOffset,
      updatedAt: p.updatedAt,
    );
  }
}
