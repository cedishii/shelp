import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sources/source_picker.dart';
import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../db/database.dart';
import '../db/tables.dart';
import 'catalog_repo.dart';
import 'library_repo.dart';
import 'new_chapters.dart';
import 'reading_repo.dart';

final catalogRepoProvider = Provider<CatalogRepo>(
  (ref) => CatalogRepo(
    ref.watch(databaseProvider),
    ref.watch(sourceRegistryProvider),
  ),
);

final libraryRepoProvider = Provider<LibraryRepo>(
  (ref) => LibraryRepo(ref.watch(databaseProvider)),
);

/// A series together with the source it was listed by.
typedef CatalogItem = ({
  String sourceId,
  String sourceName,
  SeriesSummary series,
});

/// Identifies one listing on one source.
typedef TitleRef = ({String sourceId, String key});

/// Source requests are never retried automatically: a failing site should not
/// be asked again until the user chooses to.
Duration? _noRetry(int retryCount, Object error) => null;

/// One Discover section merged across the selected sources.
class SectionResult {
  const SectionResult(this.items, this.failures);

  final List<CatalogItem> items;

  /// Sources that could not be reached, when others still answered.
  final List<SourceException> failures;
}

/// Runs [fetch] on every selected source that passes [accepts] and merges the
/// answers, taking one item from each source in turn so no source dominates.
Future<SectionResult> _merge(
  Ref ref,
  bool Function(SourceInfo info) accepts,
  Future<Paged<SeriesSummary>> Function(SourceInfo info) fetch,
) async {
  final selected = ref.watch(sourceFilterProvider);
  final sources = ref
      .watch(activeSourcesProvider)
      .map((s) => s.info)
      .where((i) => (selected.isEmpty || selected.contains(i.id)) && accepts(i))
      .toList();

  final failures = <SourceException>[];
  final lists = await Future.wait(
    sources.map((info) async {
      try {
        final page = await fetch(info);
        return <CatalogItem>[
          for (final series in page.items)
            (sourceId: info.id, sourceName: info.name, series: series),
        ];
      } on SourceException catch (e) {
        failures.add(e);
        return <CatalogItem>[];
      }
    }),
  );

  final items = <CatalogItem>[];
  final longest = lists.fold(0, (n, l) => l.length > n ? l.length : n);
  for (var i = 0; i < longest; i++) {
    for (final list in lists) {
      if (i < list.length) items.add(list[i]);
    }
  }

  if (items.isEmpty && failures.isNotEmpty) throw failures.first;
  return SectionResult(items, failures);
}

final sectionProvider = FutureProvider.family<SectionResult, CatalogSection>((
  ref,
  section,
) {
  final repo = ref.watch(catalogRepoProvider);
  return _merge(
    ref,
    (info) => info.sections.contains(section),
    (info) => repo.section(info.id, section),
  );
}, retry: _noRetry);

final searchProvider = FutureProvider.family<SectionResult, String>((
  ref,
  query,
) {
  final registry = ref.watch(sourceRegistryProvider);
  return _merge(
    ref,
    (info) => info.supportsSearch,
    (info) => registry.byId(info.id)!.search(query),
  );
}, retry: _noRetry);

final titleDetailsProvider = FutureProvider.family<SeriesDetails, TitleRef>((
  ref,
  title,
) async {
  final source = ref.watch(sourceRegistryProvider).byId(title.sourceId);
  if (source == null) throw SourceNotFound(title.sourceId, 'Unknown source');
  return source.details(title.key);
}, retry: _noRetry);

/// Every chapter of a title, newest first as the source lists them.
final chaptersProvider = FutureProvider.family<List<ChapterInfo>, TitleRef>((
  ref,
  title,
) async {
  final source = ref.watch(sourceRegistryProvider).byId(title.sourceId);
  if (source == null) throw SourceNotFound(title.sourceId, 'Unknown source');
  return source.chapters(title.key);
}, retry: _noRetry);

final bookmarkedProvider = StreamProvider.family<bool, TitleRef>(
  (ref, title) =>
      ref.watch(libraryRepoProvider).watchBookmarked(title.sourceId, title.key),
);

/// What the library holds, to keep it out of Discover.
final knownTitlesProvider = StreamProvider<KnownTitles>(
  (ref) => ref.watch(libraryRepoProvider).watchKnown(),
);

/// Whether a title has a new chapter the user has not opened yet.
final newChapterProvider = StreamProvider.family<bool, TitleRef>(
  (ref, title) =>
      ref.watch(libraryRepoProvider).watchNewChapter(title.sourceId, title.key),
);

/// Looks for new chapters of the titles that wait in Bookmarks.
final newChaptersProvider = Provider<NewChapters>(
  (ref) => NewChapters(
    ref.watch(databaseProvider),
    () => ref.read(activeSourcesProvider),
    // The chapter list read earlier no longer has every chapter.
    onFound: (sourceId, key) =>
        ref.invalidate(chaptersProvider((sourceId: sourceId, key: key))),
  ),
);

final bookmarksProvider = StreamProvider<List<SavedTitle>>(
  (ref) => ref.watch(libraryRepoProvider).watchBookmarks(),
);

/// Which library list a title is in; null when it is in none.
final readingStatusProvider = StreamProvider.family<ReadingStatus?, TitleRef>(
  (ref, title) =>
      ref.watch(libraryRepoProvider).watchStatus(title.sourceId, title.key),
);

/// The titles in one library list.
final libraryListProvider =
    StreamProvider.family<List<SavedTitle>, ReadingStatus>(
      (ref, status) => ref.watch(libraryRepoProvider).watchWithStatus(status),
    );

final readingRepoProvider = Provider<ReadingRepo>(
  (ref) => ReadingRepo(ref.watch(databaseProvider)),
);

/// Identifies one chapter of one listing.
typedef ChapterRef = ({String sourceId, String seriesKey, String chapterKey});

/// The page images of a chapter.
final chapterPagesProvider = FutureProvider.family<List<PageImage>, ChapterRef>(
  (ref, chapter) async {
    final source = ref.watch(sourceRegistryProvider).byId(chapter.sourceId);
    if (source == null) {
      throw SourceNotFound(chapter.sourceId, 'Unknown source');
    }
    return source.pages(chapter.seriesKey, chapter.chapterKey);
  },
  retry: _noRetry,
);

/// Where the user stopped in a title; null when it has not been started.
final readingPositionProvider =
    StreamProvider.family<ReadingPosition?, TitleRef>(
      (ref, title) => ref
          .watch(readingRepoProvider)
          .watchPosition(title.sourceId, title.key),
    );

/// The read keys of the chapters finished in a title.
final readKeysProvider = StreamProvider.family<Set<String>, TitleRef>(
  (ref, title) =>
      ref.watch(readingRepoProvider).watchReadKeys(title.sourceId, title.key),
);
