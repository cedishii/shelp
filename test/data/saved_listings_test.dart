import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/repos/catalog_repo.dart';
import 'package:shelp/data/repos/saved_listings.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/registry.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  SavedListings saved() => SavedListings(db, clock: () => now);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 12);
  });
  tearDown(() => db.close());

  final chapter = ChapterInfo(
    key: 'c-10-5',
    numberText: 'Chapter 10.5',
    number: 10.5,
    name: 'The Gate',
    volume: '2',
    groupName: 'Alpha',
    uploadedAt: DateTime.utc(2026, 12, 1, 8),
    locked: true,
  );
  final details = SeriesDetails(
    key: 'a',
    name: 'A',
    url: 'https://one.test/a',
    alternativeNames: const ['Also A'],
    coverUrl: 'https://one.test/a.webp',
    description: 'Text',
    author: 'Writer',
    artist: 'Artist',
    type: 'manhwa',
    status: 'ongoing',
    genres: const ['Action'],
    chapterCount: 11,
    previewChapters: [chapter],
  );

  test('a title comes back as it was saved', () async {
    expect(await saved().details('one', 'a'), isNull);
    expect(await saved().chapters('one', 'a'), isNull);
    await saved().saveDetails('one', 'a', details);
    await saved().saveChapters('one', 'a', [chapter]);

    expect((await saved().details('one', 'a'))!.toJson(), details.toJson());
    final back = (await saved().chapters('one', 'a'))!.single;
    expect(back.toJson(), chapter.toJson());
    expect(back.uploadedAt, chapter.uploadedAt);
    expect(await saved().chapters('two', 'a'), isNull);
  });

  test('refreshing Discover keeps saved titles', () async {
    await saved().saveChapters('one', 'a', [chapter]);
    await CatalogRepo(db, SourceRegistry([])).expire();
    expect(
      await saved().chapters('one', 'a', within: SavedListings.chaptersFresh),
      hasLength(1),
    );
  });

  test('a copy can be asked for only while it is recent', () async {
    await saved().saveChapters('one', 'a', [chapter]);
    now = now.add(const Duration(minutes: 31));
    const within = SavedListings.chaptersFresh;
    expect(await saved().chapters('one', 'a', within: within), isNull);
    expect(await saved().chapters('one', 'a'), hasLength(1));
  });

  test('a copy that cannot be read counts as none', () async {
    await saved().saveDetails('one', 'a', details);
    await db
        .update(db.catalogCache)
        .write(const CatalogCacheCompanion(payload: Value('{"key":')));
    expect(await saved().details('one', 'a'), isNull);
  });

  test('copies untouched for months are dropped', () async {
    await saved().saveDetails('one', 'old', details);
    now = now.add(const Duration(days: 91));
    await saved().saveDetails('one', 'a', details);
    expect(await saved().details('one', 'old'), isNull);
    expect(await saved().details('one', 'a'), isNotNull);
  });
}
