import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/db/tables.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addTitle(String name) => db
      .into(db.titles)
      .insert(
        TitlesCompanion.insert(name: name, normalizedName: name.toLowerCase()),
      );

  Future<void> addSource(String id) => db
      .into(db.sources)
      .insert(SourcesCompanion.insert(id: id, name: id.toUpperCase()));

  Future<int> addEntry(int titleId, String sourceId, String key) => db
      .into(db.sourceEntries)
      .insert(
        SourceEntriesCompanion.insert(
          titleId: titleId,
          sourceId: sourceId,
          sourceKey: key,
          url: 'https://example.test/$key',
          name: key,
        ),
      );

  test('one title can be linked to entries on several sources', () async {
    await addSource('one');
    await addSource('two');
    final title = await addTitle('Sample');
    await addEntry(title, 'one', 'sample');
    await addEntry(title, 'two', 'sample-alt');

    final entries = await (db.select(
      db.sourceEntries,
    )..where((e) => e.titleId.equals(title))).get();
    expect(entries.map((e) => e.sourceId), unorderedEquals(['one', 'two']));
  });

  test('the same listing cannot be stored twice for one source', () async {
    await addSource('one');
    final title = await addTitle('Sample');
    await addEntry(title, 'one', 'sample');
    expect(() => addEntry(title, 'one', 'sample'), throwsA(anything));
  });

  test('a library from schema v1 is kept when the app updates', () async {
    final dir = await Directory.systemTemp.createTemp('shelp_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/shelp.sqlite');

    // A v1 file: today's tables without the two columns v2 added.
    final old = AppDatabase(NativeDatabase(file));
    final id = await old
        .into(old.titles)
        .insert(TitlesCompanion.insert(name: 'Kept', normalizedName: 'kept'));
    await old
        .into(old.libraryEntries)
        .insert(
          LibraryEntriesCompanion.insert(
            titleId: Value(id),
            status: const Value(ReadingStatus.reading),
          ),
        );
    for (final column in ['new_chapter_at', 'waits_for_chapter']) {
      await old.customStatement(
        'ALTER TABLE library_entries DROP COLUMN $column',
      );
    }
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final updated = AppDatabase(NativeDatabase(file));
    final row = await updated.select(updated.libraryEntries).getSingle();
    expect(row.status, ReadingStatus.reading);
    expect(row.newChapterAt, isNull);
    expect(row.waitsForChapter, isNull);
    expect((await updated.select(updated.titles).getSingle()).name, 'Kept');
    await updated.close();
  });

  test('foreign keys are enforced', () async {
    final title = await addTitle('Sample');
    expect(() => addEntry(title, 'missing-source', 'x'), throwsA(anything));
  });

  test('status and bookmark are independent, and survive each other', () async {
    final title = await addTitle('Sample');
    await db
        .into(db.libraryEntries)
        .insert(
          LibraryEntriesCompanion.insert(
            titleId: Value(title),
            bookmarked: const Value(true),
          ),
        );

    var row = await db.select(db.libraryEntries).getSingle();
    expect(row.status, isNull);
    expect(row.bookmarked, isTrue);

    await db
        .update(db.libraryEntries)
        .write(
          const LibraryEntriesCompanion(status: Value(ReadingStatus.reading)),
        );
    row = await db.select(db.libraryEntries).getSingle();
    expect(row.status, ReadingStatus.reading);
    expect(row.bookmarked, isTrue);

    await db
        .update(db.libraryEntries)
        .write(
          const LibraryEntriesCompanion(status: Value(ReadingStatus.completed)),
        );
    row = await db.select(db.libraryEntries).getSingle();
    expect(row.status, ReadingStatus.completed);
    expect(row.bookmarked, isTrue);
  });

  test('progress is one row per title and can be overwritten', () async {
    await addSource('one');
    final title = await addTitle('Sample');
    final entry = await addEntry(title, 'one', 'sample');
    final chapter = await db
        .into(db.chapters)
        .insert(
          ChaptersCompanion.insert(
            sourceEntryId: entry,
            sourceKey: 'c1',
            numberText: 'Chapter 1',
            number: const Value(1),
          ),
        );

    Future<void> save(int page, double fraction) => db
        .into(db.progress)
        .insertOnConflictUpdate(
          ProgressCompanion.insert(
            titleId: Value(title),
            sourceEntryId: entry,
            chapterId: chapter,
            chapterNumber: const Value(1),
            pageIndex: Value(page),
            chapterFraction: Value(fraction),
          ),
        );

    await save(3, 0.2);
    await save(9, 0.6);

    final rows = await db.select(db.progress).get();
    expect(rows, hasLength(1));
    expect(rows.single.pageIndex, 9);
    expect(rows.single.chapterFraction, 0.6);
  });

  test('deleting a source entry removes its chapters', () async {
    await addSource('one');
    final title = await addTitle('Sample');
    final entry = await addEntry(title, 'one', 'sample');
    await db
        .into(db.chapters)
        .insert(
          ChaptersCompanion.insert(
            sourceEntryId: entry,
            sourceKey: 'c1',
            numberText: 'Chapter 1',
          ),
        );

    await (db.delete(db.sourceEntries)..where((e) => e.id.equals(entry))).go();
    expect(await db.select(db.chapters).get(), isEmpty);
  });
}
