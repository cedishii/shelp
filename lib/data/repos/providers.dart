import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/trace.dart';
import '../../features/sources/source_picker.dart';
import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../../sources/api/source.dart';
import '../db/database.dart';
import '../db/tables.dart';
import 'catalog_repo.dart';
import 'library_repo.dart';
import 'new_chapters.dart';
import 'reading_repo.dart';
import 'saved_listings.dart';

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

/// One list merged across the selected sources.
class SectionResult {
  const SectionResult(this.items, this.failures, {this.loading = false});

  final List<CatalogItem> items;

  /// Why some sources have nothing to show, when others do.
  final List<Object> failures;

  /// Whether some sources have yet to answer.
  final bool loading;
}

/// Merges what the selected sources that pass [accepts] have so far, taking
/// one item from each in turn so no source dominates. A slow source joins in
/// when it answers; the others do not wait for it.
AsyncValue<SectionResult> _merge(
  Ref ref,
  bool Function(SourceInfo info) accepts,
  ({AsyncValue<Object?> site, Paged<SeriesSummary>? shown}) Function(
    SourceInfo info,
  )
  read,
) {
  final selected = ref.watch(sourceFilterProvider);
  final sources = ref
      .watch(activeSourcesProvider)
      .map((s) => s.info)
      .where((i) => (selected.isEmpty || selected.contains(i.id)) && accepts(i))
      .toList();

  final failures = <Object>[];
  var loading = false;
  final lists = <List<CatalogItem>>[];
  for (final info in sources) {
    final (:site, :shown) = read(info);
    if (shown != null) {
      lists.add([
        for (final series in shown.items)
          (sourceId: info.id, sourceName: info.name, series: series),
      ]);
    } else if (site.isLoading) {
      loading = true;
    } else if (site.hasError) {
      failures.add(site.error!);
    }
  }

  final items = <CatalogItem>[];
  final longest = lists.fold(0, (n, l) => l.length > n ? l.length : n);
  for (var i = 0; i < longest; i++) {
    for (final list in lists) {
      if (i < list.length) items.add(list[i]);
    }
  }

  if (traceOn && items.isNotEmpty && !_firstItemsTraced) {
    _firstItemsTraced = true;
    trace('discover first items');
  }
  if (items.isEmpty && loading) return const AsyncLoading();
  if (items.isEmpty && failures.isNotEmpty) {
    return AsyncError(failures.first, StackTrace.empty);
  }
  return AsyncData(SectionResult(items, failures, loading: loading));
}

bool _firstItemsTraced = false;

/// One section of one source.
typedef SectionRef = ({String sourceId, CatalogSection section});

/// The copy of a section kept from last time; null without one.
final savedSectionProvider =
    FutureProvider.family<Paged<SeriesSummary>?, SectionRef>(
      (ref, at) =>
          ref.watch(catalogRepoProvider).saved(at.sourceId, at.section),
      retry: _noRetry,
    );

/// A section of one source, asked from its site when the copy is too old.
final sourceSectionProvider =
    FutureProvider.family<Paged<SeriesSummary>, SectionRef>((ref, at) async {
      final page = await ref
          .watch(catalogRepoProvider)
          .section(at.sourceId, at.section);
      if (ref.mounted) ref.invalidate(savedSectionProvider(at));
      return page;
    }, retry: _noRetry);

/// A Discover section: the copies from last time at once, each replaced when
/// its site answers.
final sectionProvider =
    Provider.family<AsyncValue<SectionResult>, CatalogSection>(
      (ref, section) =>
          _merge(ref, (info) => info.sections.contains(section), (info) {
            final at = (sourceId: info.id, section: section);
            final site = ref.watch(sourceSectionProvider(at));
            return (
              site: site,
              shown: newestOf(site, ref.watch(savedSectionProvider(at))),
            );
          }),
    );

/// The answer of one source to a search.
final sourceSearchProvider =
    FutureProvider.family<
      Paged<SeriesSummary>,
      ({String sourceId, String query})
    >(
      (ref, at) =>
          ref.watch(sourceRegistryProvider).byId(at.sourceId)!.search(at.query),
      retry: _noRetry,
    );

final searchProvider = Provider.family<AsyncValue<SectionResult>, String>(
  (ref, query) => _merge(ref, (info) => info.supportsSearch, (info) {
    final site = ref.watch(
      sourceSearchProvider((sourceId: info.id, query: query)),
    );
    return (site: site, shown: site.value);
  }),
);

final savedListingsProvider = Provider<SavedListings>(
  (ref) => SavedListings(ref.watch(databaseProvider)),
);

/// The details kept from an earlier visit; null when there are none.
final savedDetailsProvider = FutureProvider.family<SeriesDetails?, TitleRef>((
  ref,
  title,
) async {
  final saved = await ref
      .watch(savedListingsProvider)
      .details(title.sourceId, title.key);
  final source = ref.read(sourceRegistryProvider).byId(title.sourceId);
  if (saved != null && source is RemembersSeries) {
    (source as RemembersSeries).remember(saved);
  }
  return saved;
}, retry: _noRetry);

/// The chapter list kept from an earlier visit; null when there is none.
final savedChaptersProvider =
    FutureProvider.family<List<ChapterInfo>?, TitleRef>(
      (ref, title) =>
          ref.watch(savedListingsProvider).chapters(title.sourceId, title.key),
      retry: _noRetry,
    );

/// What to show of a title: the site's answer once it is here, and until
/// then, or when the site fails, the copy kept on the phone.
T? newestOf<T>(AsyncValue<T> site, AsyncValue<T?> saved) =>
    site.isLoading || site.hasError ? saved.value ?? site.value : site.value;

/// The details of a title, asked from its site unless the copy is recent.
final titleDetailsProvider = FutureProvider.family<SeriesDetails, TitleRef>((
  ref,
  title,
) async {
  final source = ref.watch(sourceRegistryProvider).byId(title.sourceId);
  if (source == null) throw SourceNotFound(title.sourceId, 'Unknown source');
  final listings = ref.watch(savedListingsProvider);
  final recent = await listings.details(
    title.sourceId,
    title.key,
    within: SavedListings.detailsFresh,
  );
  if (recent != null) return recent;
  final details = await traced(
    'details ${title.sourceId}/${title.key}',
    () => source.details(title.key),
  );
  await listings.saveDetails(title.sourceId, title.key, details);
  if (ref.mounted) ref.invalidate(savedDetailsProvider(title));
  return details;
}, retry: _noRetry);

/// Every chapter of a title, newest first as the source lists them, asked
/// from its site unless the copy is recent.
///
/// The details go first: some sources read the chapter list with the help of
/// them, and a site that just failed is not asked a second thing.
final chaptersProvider = FutureProvider.family<List<ChapterInfo>, TitleRef>((
  ref,
  title,
) async {
  final source = ref.watch(sourceRegistryProvider).byId(title.sourceId);
  if (source == null) throw SourceNotFound(title.sourceId, 'Unknown source');
  final listings = ref.watch(savedListingsProvider);
  final recent = await listings.chapters(
    title.sourceId,
    title.key,
    within: SavedListings.chaptersFresh,
  );
  if (recent != null) return recent;
  await ref.read(titleDetailsProvider(title).future);
  final chapters = await traced(
    'chapters ${title.sourceId}/${title.key}',
    () => source.chapters(title.key),
  );
  await listings.saveChapters(title.sourceId, title.key, chapters);
  if (ref.mounted) ref.invalidate(savedChaptersProvider(title));
  return chapters;
}, retry: _noRetry);

/// Asks the site for a title's chapters again, and for its details too when
/// those are what failed.
void askChaptersAgain(WidgetRef ref, TitleRef title) {
  if (ref.read(titleDetailsProvider(title)).hasError) {
    ref.invalidate(titleDetailsProvider(title));
  }
  ref.invalidate(chaptersProvider(title));
}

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
    onFound: (sourceId, key, chapters) async {
      final title = (sourceId: sourceId, key: key);
      // Kept, so Continue can offer the new chapter without asking again.
      await ref
          .read(savedListingsProvider)
          .saveChapters(sourceId, key, chapters);
      if (!ref.mounted) return;
      ref.invalidate(savedChaptersProvider(title));
      // The chapter list read earlier no longer has every chapter.
      ref.invalidate(chaptersProvider(title));
    },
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
    return traced(
      'pages ${chapter.sourceId}/${chapter.seriesKey}/${chapter.chapterKey}',
      () => source.pages(chapter.seriesKey, chapter.chapterKey),
    );
  },
  retry: _noRetry,
);

/// Chapters whose page lists were asked for ahead of time in this session.
final Set<ChapterRef> _warmed = {};

/// Asks for a chapter's page list before the user opens it, so opening it
/// does not wait for the site. Only the list: no pictures are downloaded
/// until the chapter is open. Done once per chapter; a failed try is
/// forgotten, so opening the chapter asks again.
///
/// Not background work: the user is likely to open this chapter next, and
/// the reader then waits on this very request, which must not sit behind
/// refreshes of lists.
void warmChapter(ProviderContainer container, ChapterRef chapter) {
  if (!_warmed.add(chapter)) return;
  container
      .read(chapterPagesProvider(chapter).future)
      .then<void>(
        (_) {},
        onError: (Object _) {
          _warmed.remove(chapter);
          container.invalidate(chapterPagesProvider(chapter));
        },
      );
}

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
