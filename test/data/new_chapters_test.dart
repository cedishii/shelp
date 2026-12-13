import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/db/tables.dart';
import 'package:shelp/data/repos/library_repo.dart';
import 'package:shelp/data/repos/new_chapters.dart';
import 'package:shelp/data/repos/reading_repo.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/source.dart';

import '../sources/registry_test.dart' show FakeSource;

ChapterInfo _ch(int n, {bool locked = false, DateTime? at}) => ChapterInfo(
  key: '$n',
  numberText: 'Chapter $n',
  number: n.toDouble(),
  locked: locked,
  uploadedAt: at,
);

class _QuickSource extends FakeSource implements NewestChapters {
  _QuickSource(List<ChapterInfo> all) : super('one', 'One', chapterList: all);

  List<ChapterInfo> newest = const [];

  @override
  Future<List<ChapterInfo>> newestChapters(String seriesKey) async => newest;
}

void main() {
  late AppDatabase db;
  late LibraryRepo library;
  late ReadingRepo reading;
  late FakeSource site;
  late NewChapters checker;
  late DateTime now;
  final found = <String>[];

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepo(db);
    reading = ReadingRepo(db);
    site = FakeSource('one', 'One', chapterList: [_ch(2), _ch(1)]);
    now = DateTime.now();
    found.clear();
    checker = NewChapters(
      db,
      () => [site],
      onFound: (s, k, _) async => found.add('$s/$k'),
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  /// Reads chapter [n] of a title, to its end unless [finish] is false.
  Future<int> read(String key, int n, {bool finish = true}) async {
    final id = await library.ensureTitle(
      'one',
      'One',
      SeriesDetails(key: key, name: key, url: 'https://one.test/$key'),
    );
    await reading.startReading('one', key);
    await reading.savePosition(
      sourceId: 'one',
      seriesKey: key,
      chapter: _ch(n),
      pageIndex: 1,
      pageOffset: 1,
      pageCount: 2,
    );
    if (finish) await reading.setRead('one', key, _ch(n));
    return id;
  }

  Future<List<SavedTitle>> inReading() =>
      library.watchWithStatus(ReadingStatus.reading).first;
  Future<List<String>> bookmarks() async => [
    for (final s in await library.watchBookmarks().first) s.title.name,
  ];

  test('a new chapter brings a caught-up title back to Reading', () async {
    await library.caughtUp(await read('a', 2));
    expect((await checker.check()).found, 0);
    expect(await bookmarks(), ['a']);

    site.chapterList = [_ch(3), _ch(2), _ch(1)];
    now = now.add(const Duration(hours: 4));
    expect((await checker.check()).found, 1);
    expect(found, ['one/a']);
    expect(await bookmarks(), isEmpty);
    final back = (await inReading()).single;
    expect(back.title.name, 'a');
    expect(back.newChapter, isTrue);

    // Opening a chapter clears the mark; finishing it starts over.
    await read('a', 3);
    expect((await inReading()).single.newChapter, isFalse);
  });

  test('a check set aside for the user is not counted as failing', () async {
    await library.caughtUp(await read('a', 2));
    site.chapterFailure = const SetAside('one');
    final result = await checker.check();
    expect(result.failed, 0);

    // Not held back for an hour like a site that failed.
    site.chapterFailure = null;
    site.chapterList = [_ch(3), _ch(2), _ch(1)];
    expect((await checker.check()).found, 1);
  });

  test('the newest few are enough when there is nothing new', () async {
    final quick = _QuickSource([_ch(3), _ch(2), _ch(1)]);
    quick.newest = [_ch(2)];
    final check = NewChapters(db, () => [quick], clock: () => now);
    await library.caughtUp(await read('a', 2));
    expect((await check.check(asked: true)).found, 0);
    expect(quick.chapterCalls, 0);

    // Something new: now the whole list is worth asking for.
    quick.newest = [_ch(3), _ch(2)];
    now = now.add(const Duration(minutes: 2));
    expect((await check.check(asked: true)).found, 1);
    expect(quick.chapterCalls, 1);
  });

  test('a locked chapter counts once it opens', () async {
    await library.caughtUp(await read('a', 2));
    site.chapterList = [_ch(3, locked: true), _ch(2), _ch(1)];
    expect((await checker.check(asked: true)).found, 0);

    site.chapterList = [_ch(3), _ch(2), _ch(1)];
    now = now.add(const Duration(minutes: 2));
    expect((await checker.check(asked: true)).found, 1);
  });

  test('titles saved for later or set aside are left alone', () async {
    final never = await library.ensureTitle(
      'one',
      'One',
      const SeriesDetails(key: 'never', name: 'never', url: ''),
    );
    await library.setBookmarked(never, true);
    await library.setBookmarked(await read('midway', 1, finish: false), true);
    // Finished chapter 1 with an older chapter 2 already out.
    site.chapterList = [_ch(2, at: DateTime(2020)), _ch(1)];
    await library.setBookmarked(await read('paused', 1), true);

    expect((await checker.check()).found, 0);
    final calls = site.chapterCalls;
    expect(calls, 1, reason: 'only "paused" had to be looked at');

    site.chapterList = [_ch(3, at: now), _ch(2), _ch(1)];
    now = now.add(const Duration(days: 7));
    expect((await checker.check()).found, 0);
    expect(site.chapterCalls, calls, reason: 'none of them waits');
    expect(await bookmarks(), hasLength(3));
  });

  test('a title bookmarked before shelp kept track is recognised', () async {
    // Bookmarked by hand after finishing the newest chapter.
    await library.setBookmarked(await read('a', 2), true);
    await checker.check();
    site.chapterList = [_ch(3), _ch(2), _ch(1)];
    now = now.add(const Duration(hours: 4));
    expect((await checker.check()).found, 1);

    // And one whose new chapter was already out at the first check.
    await library.setBookmarked(await read('b', 2), true);
    site.chapterList = [_ch(3, at: now), _ch(2), _ch(1)];
    expect((await checker.check()).found, 1);
  });

  test('putting a new chapter away does not bring it straight back', () async {
    final id = await read('a', 2);
    await library.caughtUp(id);
    site.chapterList = [_ch(3, at: now), _ch(2), _ch(1)];
    expect((await checker.check()).found, 1);

    await library.setBookmarked(id, true);
    now = now.add(const Duration(hours: 4));
    expect((await checker.check()).found, 0);
    expect(await bookmarks(), ['a']);
  });

  test(
    'sites are asked at most every three hours, unless the user asks',
    () async {
      await library.caughtUp(await read('a', 2));
      await checker.check();
      await checker.check();
      expect(site.chapterCalls, 1);

      now = now.add(const Duration(minutes: 5));
      await checker.check(asked: true);
      expect(site.chapterCalls, 2);

      now = now.add(const Duration(hours: 4));
      await checker.check();
      expect(site.chapterCalls, 3);
    },
  );

  test(
    'a site that does not answer is asked once, and loses nothing',
    () async {
      await library.caughtUp(await read('a', 2));
      await library.caughtUp(await read('b', 2));
      site.chapterFailure = const ChallengeRequired(
        'one',
        url: 'https://one.test',
      );

      final result = await checker.check();
      expect(result, (found: 0, failed: 2, needsVerification: true));
      expect(site.chapterCalls, 1);
      expect(await bookmarks(), hasLength(2));
      await checker.check();
      expect(site.chapterCalls, 1, reason: 'not again by itself');

      // After the browser check the user asks, without having to wait.
      site.chapterFailure = null;
      site.chapterList = [_ch(3), _ch(2)];
      expect((await checker.check(asked: true)).found, 2);
    },
  );

  test('the order is: read last, new chapters, then the rest', () {
    final at = DateTime(2026);
    SavedTitle t(int id, {bool isNew = false}) => (
      title: TitleRow(
        id: id,
        name: '$id',
        normalizedName: '$id',
        createdAt: at,
      ),
      entry: SourceEntryRow(
        id: id,
        titleId: id,
        sourceId: 'one',
        sourceKey: '$id',
        url: '',
        name: '$id',
        linkOrigin: 'auto',
      ),
      newChapter: isNew,
    );
    List<int> order(List<SavedTitle> l) => [
      for (final s in readingOrder(l)) s.title.id,
    ];

    expect(order([t(1, isNew: true), t(2), t(3, isNew: true), t(4), t(5)]), [
      2,
      1,
      3,
      4,
      5,
    ]);
    expect(order([t(1, isNew: true)]), [1]);
    expect(order([]), isEmpty);
  });
}
