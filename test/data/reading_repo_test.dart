import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/db/tables.dart';
import 'package:shelp/data/repos/library_repo.dart';
import 'package:shelp/data/repos/reading_repo.dart';
import 'package:shelp/sources/api/models.dart';

const _details = SeriesDetails(
  key: 'ashen-crown',
  name: 'Ashen Crown',
  url: 'https://one.test/ashen-crown',
);
const _ch1 = ChapterInfo(key: 'c1', numberText: 'Chapter 1', number: 1);
const _ch2 = ChapterInfo(key: 'c2', numberText: 'Chapter 2', number: 2);

void main() {
  late AppDatabase db;
  late LibraryRepo library;
  late ReadingRepo reading;
  late int titleId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepo(db);
    reading = ReadingRepo(db);
    titleId = await library.ensureTitle('one', 'One', _details);
  });
  tearDown(() => db.close());

  Future<void> save(ChapterInfo c, int page, double offset) =>
      reading.savePosition(
        sourceId: 'one',
        seriesKey: 'ashen-crown',
        chapter: c,
        pageIndex: page,
        pageOffset: offset,
        pageCount: 10,
      );

  test('a title not started has no position', () async {
    expect(await reading.position('one', 'ashen-crown'), isNull);
  });

  test('the position is kept exactly and replaced by the next save', () async {
    await save(_ch1, 3, 0.25);
    var p = await reading.position('one', 'ashen-crown');
    expect(p!.chapterKey, 'c1');
    expect(p.chapterLabel, 'Chapter 1');
    expect(p.pageIndex, 3);
    expect(p.pageOffset, 0.25);

    await save(_ch2, 0, 0.9);
    p = await reading.position('one', 'ashen-crown');
    expect(p!.chapterKey, 'c2');
    expect(p.chapterNumber, 2);
    expect(p.pageOffset, 0.9);
    expect(await db.select(db.progress).get(), hasLength(1));
    expect(await db.select(db.chapters).get(), hasLength(2));
  });

  test('saving for a listing that is not stored does nothing', () async {
    await reading.savePosition(
      sourceId: 'two',
      seriesKey: 'unknown',
      chapter: _ch1,
      pageIndex: 1,
      pageOffset: 0,
      pageCount: 5,
    );
    expect(await db.select(db.progress).get(), isEmpty);
  });

  test('reading a chapter part-way does not mark it read', () async {
    await save(_ch1, 5, 0);
    expect(await reading.watchReadKeys('one', 'ashen-crown').first, isEmpty);
    final row = await db.select(db.chapterReads).getSingle();
    expect(row.lastFraction, 0.5);
  });

  test('a finished chapter is read, by number, and can be unmarked', () async {
    await save(_ch1, 9, 1);
    await reading.setRead('one', 'ashen-crown', _ch1);
    await reading.setRead('one', 'ashen-crown', _ch2);
    expect(await reading.watchReadKeys('one', 'ashen-crown').first, {
      'n:1',
      'n:2',
    });
    // The same number under another key counts as the same chapter.
    expect(
      readKeyOf(const ChapterInfo(key: 'x', numberText: 'Ch 1', number: 1)),
      'n:1',
    );
    expect(readKeyOf(const ChapterInfo(key: 'x', numberText: 'Extra')), 'k:x');

    await reading.setRead('one', 'ashen-crown', _ch1, read: false);
    expect(await reading.watchReadKeys('one', 'ashen-crown').first, {'n:2'});
  });

  test('starting to read moves a title into Reading', () async {
    await reading.startReading('one', 'ashen-crown');
    expect(
      await library.watchStatus('one', 'ashen-crown').first,
      ReadingStatus.reading,
    );

    await library.setStatus(titleId, ReadingStatus.dropped);
    await reading.startReading('one', 'ashen-crown');
    expect(
      await library.watchStatus('one', 'ashen-crown').first,
      ReadingStatus.reading,
    );
  });

  test('re-reading a completed title leaves it in Archive', () async {
    await library.setStatus(titleId, ReadingStatus.completed);
    await reading.startReading('one', 'ashen-crown');
    expect(
      await library.watchStatus('one', 'ashen-crown').first,
      ReadingStatus.completed,
    );
  });

  test('starting to read keeps a bookmark', () async {
    await library.setBookmarked(titleId, true);
    await reading.startReading('one', 'ashen-crown');
    expect(await library.watchBookmarked('one', 'ashen-crown').first, isTrue);
  });
}
