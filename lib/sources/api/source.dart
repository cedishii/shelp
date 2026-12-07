import 'models.dart';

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
  Future<List<ChapterInfo>> chapters(String seriesKey);

  /// The page images of one chapter, in reading order.
  Future<List<PageImage>> pages(String seriesKey, String chapterKey);
}
