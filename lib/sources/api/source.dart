import 'models.dart';

/// A source that can tell a series' newest few chapters much more cheaply
/// than its whole list. Newest first, without gaps.
abstract interface class NewestChapters {
  Future<List<ChapterInfo>> newestChapters(String seriesKey);
}

/// A source that can use details kept from an earlier visit, so it can reach
/// a series' pages without asking its site to look the series up again.
abstract interface class RemembersSeries {
  void remember(SeriesDetails details);
}

/// One reading site. The rest of the app only ever talks to this interface.
///
/// Implementations throw a [SourceException] subtype (see exceptions.dart) for
/// every failure the UI should react to.
abstract interface class Source {
  SourceInfo get info;

  /// Lists a catalog section, one page at a time.
  Future<Paged<SeriesSummary>> browse(BrowseRequest request);

  Future<Paged<SeriesSummary>> search(String query, {int page = 1});

  Future<SeriesDetails> details(String seriesKey);

  /// All chapters of a series, in the order the source lists them.
  ///
  /// A source may answer from memory. With [fresh] it asks the site again, to
  /// find chapters that came out since.
  Future<List<ChapterInfo>> chapters(String seriesKey, {bool fresh = false});

  /// The page images of one chapter, in reading order.
  Future<List<PageImage>> pages(String seriesKey, String chapterKey);
}
