import 'package:drift/drift.dart';

import '../../core/chapter_order.dart';
import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/source.dart';
import '../db/database.dart';
import '../net/request_lane.dart';
import '../db/tables.dart';
import 'reading_repo.dart';

/// What one round of checking came to.
typedef NewChaptersResult = ({
  /// Titles that went back to Reading.
  int found,

  /// Titles whose site did not answer.
  int failed,

  /// Whether a site wants its browser check done first.
  bool needsVerification,
});

/// Looks for new chapters of the titles the user is caught up on, and puts
/// the ones that have any back in Reading.
///
/// Only titles that wait are asked about: a title bookmarked for later, or
/// set aside part-way, stays in Bookmarks however many chapters it gets.
class NewChapters {
  NewChapters(
    this._db,
    this._sources, {
    this.onFound,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final AppDatabase _db;

  /// The sources that are switched on right now.
  final List<Source> Function() _sources;

  /// Called for each listing that has a new chapter, with its full list.
  final Future<void> Function(
    String sourceId,
    String seriesKey,
    List<ChapterInfo> chapters,
  )?
  onFound;
  final DateTime Function() _now;

  /// How long an answer is good for when nobody asked for a check.
  static const every = Duration(hours: 3);

  /// The same when the user did ask, so repeated pulls do not pile up.
  static const everyAsked = Duration(minutes: 1);

  /// Last failed try per listing. Kept in memory only: a restart may retry.
  final Map<int, DateTime> _failedAt = {};
  Future<NewChaptersResult>? _running;

  /// Checks the titles that are due. With [asked], the user wants to know
  /// now, so everything not checked in the last minute is due.
  Future<NewChaptersResult> check({bool asked = false}) async {
    final running = _running;
    if (running != null) {
      final result = await running;
      if (!asked) return result;
    }
    final mine = _check(asked);
    _running = mine;
    try {
      return await mine;
    } finally {
      if (identical(_running, mine)) _running = null;
    }
  }

  Future<NewChaptersResult> _check(bool asked) async {
    final sources = {for (final s in _sources()) s.info.id: s};
    final due = <String, List<_Waiting>>{};
    for (final w in await _waiting()) {
      if (!sources.containsKey(w.entry.sourceId) || !_isDue(w, asked)) continue;
      due.putIfAbsent(w.entry.sourceId, () => []).add(w);
    }

    var found = 0;
    var failed = 0;
    var needsVerification = false;
    // Sites side by side, but one title at a time on each, so a page the
    // user opens meanwhile waits for one request at most.
    await Future.wait(
      due.entries.map((site) async {
        for (final (i, w) in site.value.indexed) {
          try {
            // Pages the user opens meanwhile go first.
            final chapters = await inBackground(
              () => _ask(sources[site.key]!, w),
            );
            if (await _apply(w, chapters)) {
              found++;
              await onFound?.call(
                w.entry.sourceId,
                w.entry.sourceKey,
                chapters,
              );
            }
          } on SetAside {
            // Stopped for the user's own reading: try again next time.
            break;
          } on SourceException catch (e) {
            _failedAt[w.entry.id] = _now();
            failed++;
            if (e is ChallengeRequired) needsVerification = true;
            // The site itself is not answering; leave its other titles alone.
            if (e is ChallengeRequired ||
                e is RateLimited ||
                e is SourceOffline) {
              final rest = site.value.skip(i + 1);
              for (final r in rest) {
                _failedAt[r.entry.id] = _now();
              }
              failed += rest.length;
              break;
            }
          }
        }
      }),
    );
    return (found: found, failed: failed, needsVerification: needsVerification);
  }

  /// The chapters to judge a title by: the newest few when they show there
  /// is nothing new, which is the usual answer, or else the whole list.
  Future<List<ChapterInfo>> _ask(Source source, _Waiting w) async {
    if (source is NewestChapters) {
      final newest = await (source as NewestChapters).newestChapters(
        w.entry.sourceKey,
      );
      final last = _lastIn(newest, w);
      if (last != null) {
        final next = neighboursOf(newest, last.key).next;
        if (next == null || next.locked) return newest;
      }
    }
    return source.chapters(w.entry.sourceKey, fresh: true);
  }

  /// The chapter read last, in [chapters]. A site may rename its chapter
  /// addresses; the number still finds it.
  static ChapterInfo? _lastIn(List<ChapterInfo> chapters, _Waiting w) =>
      chapters.where((c) => c.key == w.last.key).firstOrNull ??
      (w.last.number == null
          ? null
          : chapters.where((c) => c.number == w.last.number).firstOrNull);

  bool _isDue(_Waiting w, bool asked) {
    bool within(DateTime? at, Duration time) =>
        at != null && _now().difference(at) < time;
    if (asked) return !within(w.entry.chaptersFetchedAt, everyAsked);
    return !within(w.entry.chaptersFetchedAt, every) &&
        !within(_failedAt[w.entry.id], every);
  }

  /// Bookmarked titles that wait for a chapter, on the site they were last
  /// read on.
  Future<List<_Waiting>> _waiting() async {
    final rows =
        await (_db.select(_db.libraryEntries).join([
              innerJoin(
                _db.progress,
                _db.progress.titleId.equalsExp(_db.libraryEntries.titleId),
              ),
              innerJoin(
                _db.sourceEntries,
                _db.sourceEntries.id.equalsExp(_db.progress.sourceEntryId),
              ),
              innerJoin(
                _db.chapters,
                _db.chapters.id.equalsExp(_db.progress.chapterId),
              ),
            ])..where(
              _db.libraryEntries.bookmarked.equals(true) &
                  _db.libraryEntries.status.isNull() &
                  (_db.libraryEntries.waitsForChapter.isNull() |
                      _db.libraryEntries.waitsForChapter.equals(true)),
            ))
            .get();

    final out = <_Waiting>[];
    for (final row in rows) {
      final library = row.readTable(_db.libraryEntries);
      final chapter = row.readTable(_db.chapters);
      final last = ChapterInfo(
        key: chapter.sourceKey,
        numberText: chapter.numberText,
        number: chapter.number,
      );
      final known = library.waitsForChapter ?? false;
      if (!known && !await _isRead(library.titleId, last)) {
        // Stopped inside a chapter: set aside, not waiting.
        await _setWaits(library.titleId, false);
        continue;
      }
      out.add((
        titleId: library.titleId,
        entry: row.readTable(_db.sourceEntries),
        last: last,
        lastReadAt: row.readTable(_db.progress).updatedAt,
        known: known,
      ));
    }
    return out;
  }

  Future<bool> _isRead(int titleId, ChapterInfo chapter) async =>
      await (_db.select(_db.chapterReads)..where(
            (r) =>
                r.titleId.equals(titleId) &
                r.readKey.equals(readKeyOf(chapter)) &
                r.completed.equals(true),
          ))
          .getSingleOrNull() !=
      null;

  /// Records the answer for one title. Returns whether it went back to
  /// Reading.
  Future<bool> _apply(_Waiting w, List<ChapterInfo> chapters) async {
    _failedAt.remove(w.entry.id);
    await (_db.update(_db.sourceEntries)..where((e) => e.id.equals(w.entry.id)))
        .write(SourceEntriesCompanion(chaptersFetchedAt: Value(_now())));

    final last = _lastIn(chapters, w);
    if (last == null) return false;

    final next = neighboursOf(chapters, last.key).next;
    if (next == null || next.locked) {
      // Nothing to read yet. A locked chapter counts once it opens.
      if (!w.known) await _setWaits(w.titleId, true);
      return false;
    }
    if (!w.known && !_onOrAfterDay(next.uploadedAt, w.lastReadAt)) {
      // There was more to read when the user stopped, so it was set aside.
      await _setWaits(w.titleId, false);
      return false;
    }

    final now = _now();
    // Only if the title still waits: the user may have moved it meanwhile.
    final moved =
        await (_db.update(_db.libraryEntries)..where(
              (l) =>
                  l.titleId.equals(w.titleId) &
                  l.bookmarked.equals(true) &
                  l.status.isNull(),
            ))
            .write(
              LibraryEntriesCompanion(
                status: const Value(ReadingStatus.reading),
                bookmarked: const Value(false),
                statusChangedAt: Value(now),
                newChapterAt: Value(now),
                waitsForChapter: const Value(null),
              ),
            );
    return moved > 0;
  }

  Future<void> _setWaits(int titleId, bool waits) =>
      (_db.update(_db.libraryEntries)..where((l) => l.titleId.equals(titleId)))
          .write(LibraryEntriesCompanion(waitsForChapter: Value(waits)));

  /// Whether [at] is on the day of [day] or later. Many sites give a chapter
  /// a date without a time.
  static bool _onOrAfterDay(DateTime? at, DateTime day) {
    if (at == null) return false;
    final a = at.toLocal();
    final d = day.toLocal();
    return !DateTime(
      a.year,
      a.month,
      a.day,
    ).isBefore(DateTime(d.year, d.month, d.day));
  }
}

typedef _Waiting = ({
  int titleId,
  SourceEntryRow entry,

  /// The chapter the user finished last.
  ChapterInfo last,
  DateTime lastReadAt,

  /// Whether the title is known to wait. Titles bookmarked by hand, or before
  /// shelp kept track, are judged on the first check.
  bool known,
});
