import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/db/tables.dart';
import 'package:shelp/data/repos/catalog_repo.dart';
import 'package:shelp/data/repos/library_repo.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/registry.dart';

import '../sources/registry_test.dart' show FakeSource;

const _sample = [
  SeriesSummary(
    key: 'ashen-crown',
    name: 'Ashen Crown',
    url: 'https://one.test/ashen-crown',
    alternativeNames: ['Crown of Ash'],
    latestChapterNumber: 12,
  ),
  SeriesSummary(
    key: 'glasswing',
    name: 'Glasswing',
    url: 'https://one.test/glasswing',
  ),
];

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('CatalogRepo', () {
    late FakeSource source;
    late DateTime now;
    late CatalogRepo repo;

    setUp(() {
      source = FakeSource('one', 'One', series: _sample);
      now = DateTime(2026, 12, 7, 12);
      repo = CatalogRepo(db, SourceRegistry([source]), clock: () => now);
    });

    test('a fresh copy is served from the cache without a request', () async {
      final first = await repo.section('one', CatalogSection.latest);
      final second = await repo.section('one', CatalogSection.latest);

      expect(source.browseCalls, 1);
      expect(second.items.map((s) => s.name), first.items.map((s) => s.name));
      expect(second.items.first.alternativeNames, ['Crown of Ash']);
      expect(second.items.first.latestChapterNumber, 12);
    });

    test('a stale copy is refreshed', () async {
      await repo.section('one', CatalogSection.latest);
      await repo.section('one', CatalogSection.popular);
      now = now.add(const Duration(minutes: 61));
      await repo.section('one', CatalogSection.latest);
      expect(source.browseCalls, 3);
      // Popular hardly changes within a day.
      await repo.section('one', CatalogSection.popular);
      expect(source.browseCalls, 3);
    });

    test('a stale copy is still shown when the refresh fails', () async {
      await repo.section('one', CatalogSection.latest);
      now = now.add(const Duration(hours: 2));
      source.failure = const SourceOffline('one');

      final result = await repo.section('one', CatalogSection.latest);
      expect(result.items, hasLength(2));
    });

    test('with nothing cached, the failure is reported', () async {
      source.failure = const SourceOffline('one');
      expect(
        () => repo.section('one', CatalogSection.latest),
        throwsA(isA<SourceOffline>()),
      );
    });

    test(
      'sections are cached separately, and expire keeps the copies',
      () async {
        await repo.section('one', CatalogSection.latest);
        await repo.section('one', CatalogSection.popular);
        expect(source.browseCalls, 2);

        await repo.expire();
        expect(
          (await repo.saved('one', CatalogSection.popular))!.items,
          hasLength(2),
        );
        await repo.section('one', CatalogSection.latest);
        await repo.section('one', CatalogSection.popular);
        expect(source.browseCalls, 4);
      },
    );
  });

  group('LibraryRepo', () {
    late LibraryRepo repo;
    const details = SeriesDetails(
      key: 'ashen-crown',
      name: 'Ashen Crown',
      url: 'https://one.test/ashen-crown',
      alternativeNames: ['Crown of Ash', 'ASHEN CROWN!', '재의 왕관'],
      author: 'Sample Author',
    );

    setUp(() => repo = LibraryRepo(db));

    test('storing a listing twice keeps one title', () async {
      final a = await repo.ensureTitle('one', 'One', details);
      final b = await repo.ensureTitle('one', 'One', details);
      expect(b, a);
      expect(await db.select(db.titles).get(), hasLength(1));
      expect(await db.select(db.sourceEntries).get(), hasLength(1));
    });

    test('every distinct name is kept as an alias, once', () async {
      await repo.ensureTitle('one', 'One', details);
      final aliases = await db.select(db.titleAliases).get();
      // "ASHEN CROWN!" normalizes to the same form as the main name.
      expect(
        aliases.map((a) => a.normalizedAlias),
        unorderedEquals(['ashen crown', 'crown of ash', '재의 왕관']),
      );
    });

    test(
      'the same key on another source is a separate title for now',
      () async {
        await repo.ensureTitle('one', 'One', details);
        await repo.ensureTitle('two', 'Two', details);
        expect(await db.select(db.titles).get(), hasLength(2));
      },
    );

    test('bookmarking shows in the list and can be undone', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      expect(await repo.watchBookmarked('one', 'ashen-crown').first, isFalse);

      await repo.setBookmarked(id, true);
      expect(await repo.watchBookmarked('one', 'ashen-crown').first, isTrue);
      final saved = await repo.watchBookmarks().first;
      expect(saved.single.title.name, 'Ashen Crown');
      expect(saved.single.entry.sourceId, 'one');

      await repo.setBookmarked(id, false);
      expect(await repo.watchBookmarks().first, isEmpty);
    });

    test('bookmarking a title in Reading moves it to Bookmarks', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      await repo.setStatus(id, ReadingStatus.reading);
      await repo.setBookmarked(id, true);
      final row = await db.select(db.libraryEntries).getSingle();
      expect(row.status, isNull);
      expect(row.bookmarked, isTrue);
      expect(await repo.watchWithStatus(ReadingStatus.reading).first, isEmpty);
    });

    test('bookmarking keeps On hold, Dropped and Completed', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      for (final status in [
        ReadingStatus.onHold,
        ReadingStatus.dropped,
        ReadingStatus.completed,
      ]) {
        await repo.setStatus(id, status);
        await repo.setBookmarked(id, true);
        expect(await repo.watchStatus('one', 'ashen-crown').first, status);
        await repo.setBookmarked(id, false);
      }
    });

    test('the library knows its titles, their listings and names', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      expect((await repo.watchKnown().first).listings, isEmpty);

      await repo.setBookmarked(id, true);
      final known = await repo.watchKnown().first;
      expect(known.listings, {'one/ashen-crown'});
      // A copy on another site, by its name or by another name.
      expect(
        known.has(
          'two',
          const SeriesSummary(key: 'x', name: 'The Ashen Crown!', url: ''),
        ),
        isTrue,
      );
      expect(
        known.has(
          'two',
          const SeriesSummary(
            key: 'y',
            name: 'Something Else',
            url: '',
            alternativeNames: ['Crown of Ash'],
          ),
        ),
        isTrue,
      );
      expect(
        known.has(
          'two',
          const SeriesSummary(key: 'z', name: 'Iron Gate', url: ''),
        ),
        isFalse,
      );

      // Out of every list and not bookmarked: no longer held.
      await repo.setBookmarked(id, false);
      expect((await repo.watchKnown().first).listings, isEmpty);
    });

    test('caught up: Reading moves to Bookmarks, Completed stays', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      await repo.setStatus(id, ReadingStatus.reading);
      expect(await repo.caughtUp(id), isTrue);
      expect(await repo.watchStatus('one', 'ashen-crown').first, isNull);
      expect(await repo.watchBookmarked('one', 'ashen-crown').first, isTrue);
      expect(await repo.caughtUp(id), isFalse, reason: 'already waiting');

      await repo.setStatus(id, ReadingStatus.completed);
      await repo.setBookmarked(id, false);
      expect(await repo.caughtUp(id), isFalse);
      expect(
        await repo.watchStatus('one', 'ashen-crown').first,
        ReadingStatus.completed,
      );
      expect(await repo.watchBookmarked('one', 'ashen-crown').first, isFalse);
    });

    test('a title moves between library lists and out again', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      expect(await repo.watchStatus('one', 'ashen-crown').first, isNull);

      await repo.setStatus(id, ReadingStatus.reading);
      expect(
        await repo.watchStatus('one', 'ashen-crown').first,
        ReadingStatus.reading,
      );
      expect(
        (await repo.watchWithStatus(ReadingStatus.reading).first)
            .single
            .title
            .name,
        'Ashen Crown',
      );

      await repo.setStatus(id, ReadingStatus.onHold);
      expect(await repo.watchWithStatus(ReadingStatus.reading).first, isEmpty);
      expect(
        await repo.watchWithStatus(ReadingStatus.onHold).first,
        hasLength(1),
      );

      await repo.setStatus(id, null);
      expect(await repo.watchStatus('one', 'ashen-crown').first, isNull);
      expect(await repo.watchWithStatus(ReadingStatus.onHold).first, isEmpty);
    });

    test('completing records when, and undoing clears it', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      await repo.setStatus(id, ReadingStatus.completed);
      var row = await db.select(db.libraryEntries).getSingle();
      expect(row.completedAt, isNotNull);
      expect(
        await repo.watchWithStatus(ReadingStatus.completed).first,
        hasLength(1),
      );

      await repo.setStatus(id, ReadingStatus.reading);
      row = await db.select(db.libraryEntries).getSingle();
      expect(row.completedAt, isNull);
    });

    test('status and bookmark do not disturb each other', () async {
      final id = await repo.ensureTitle('one', 'One', details);
      await repo.setBookmarked(id, true);
      await repo.setStatus(id, ReadingStatus.dropped);
      await repo.setStatus(id, null);
      expect(await repo.watchBookmarked('one', 'ashen-crown').first, isTrue);

      await repo.setStatus(id, ReadingStatus.reading);
      await repo.setBookmarked(id, false);
      expect(
        await repo.watchStatus('one', 'ashen-crown').first,
        ReadingStatus.reading,
      );
      expect(await db.select(db.libraryEntries).get(), hasLength(1));
    });
  });
}
