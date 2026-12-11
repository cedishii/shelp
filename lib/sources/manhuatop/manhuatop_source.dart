import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

import '../../core/chapter_number.dart';
import '../../data/net/source_http.dart';
import '../api/exceptions.dart';
import '../api/models.dart';
import '../api/source.dart';

/// ManhuaTop. Behaviour observed on 2026-12-09; see docs/SOURCES.md.
///
/// Server-rendered HTML. The series page lists chapters only on its
/// "Chapters" tab, 50 at a time (`?tab=chapters&chapter_page=N`). The site's
/// `/api/` is closed to automated clients by its robots rules (except the
/// reader endpoint, which is not needed), so it is not used.
class ManhuaTopSource implements Source {
  ManhuaTopSource(this._http);

  static const id = 'manhuatop';
  static const _base = 'https://manhuatop.org';

  /// A guard against a page that keeps offering a next page.
  static const _maxChapterPages = 100;

  final SourceHttp _http;

  @override
  final SourceInfo info = const SourceInfo(
    id: id,
    name: 'ManhuaTop',
    baseUrl: _base,
    sections: {
      CatalogSection.trending,
      CatalogSection.popular,
      CatalogSection.latest,
    },
  );

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) async {
    final sort = switch (request.section) {
      CatalogSection.trending => 'trending-week',
      CatalogSection.popular => 'views',
      CatalogSection.latest => 'latest_update',
      CatalogSection.recentlyAdded => throw SourceChanged(
        id,
        'Recently added is not offered',
      ),
    };
    final path = request.page > 1
        ? '/series/page/${request.page}/'
        : '/series/';
    return _list(
      Uri.parse('$_base$path').replace(queryParameters: {'sort': sort}),
      next: '/series/page/${request.page + 1}/',
    );
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) async {
    final base = Uri.parse(_base)
        .replace(pathSegments: ['search', query.trim(), '']);
    return _list(
      page > 1 ? base.replace(queryParameters: {'page': '$page'}) : base,
      next: 'page=${page + 1}',
    );
  }

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    final doc = await _page(_seriesUrl(seriesKey));
    final name = _clean(doc.querySelector('h1#manga-title')?.text);
    if (name == null) throw SourceChanged(id, 'No title on the series page');

    List<String> listed(String label) {
      for (final row in doc.querySelectorAll('dl.metadata-list > div')) {
        if (_clean(row.querySelector('dt')?.text)?.toLowerCase() == label) {
          return [
            for (final a in row.querySelectorAll('dd a'))
              if (_clean(a.text) case final t?
                  when t.toLowerCase() != 'updating')
                t,
          ];
        }
      }
      return const [];
    }

    final authors = listed('author');
    final artists = listed('artist');
    final types = listed('type');

    return SeriesDetails(
      key: seriesKey,
      name: name,
      url: _seriesUrl(seriesKey),
      alternativeNames: [
        for (final part
            in (_clean(doc.querySelector('.alternative-title')?.text) ?? '')
                .split(RegExp(r'\s+/\s+|\s*;\s*')))
          if (_clean(part) case final alt? when alt != name) alt,
      ],
      coverUrl: _clean(
        doc.querySelector('.detail-cover img')?.attributes['src'],
      ),
      description: _clean(doc.querySelector('.rich-content.synopsis')?.text),
      author: authors.isEmpty ? null : authors.join(', '),
      artist: artists.isEmpty ? null : artists.join(', '),
      type: types.isEmpty ? null : types.first.toLowerCase(),
      status: _clean(doc.querySelector('.status-badge')?.text)?.toLowerCase(),
      genres: listed('genre'),
    );
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    final out = <ChapterInfo>[];
    final seen = <String>{};
    for (var n = 1; n <= _maxChapterPages; n++) {
      final url = Uri.parse(_seriesUrl(seriesKey)).replace(
        queryParameters: {'tab': 'chapters', if (n > 1) 'chapter_page': '$n'},
      );
      final doc = await _page(url.toString());
      final items = doc.querySelectorAll('article.chapter-item a[href]');
      if (n == 1 &&
          items.isEmpty &&
          doc.querySelector('#manga-title') == null) {
        throw SourceChanged(id, 'No chapter list on the series page');
      }
      for (final a in items) {
        final key = _lastSegment(a.attributes['href']);
        if (key == null || !seen.add(key)) continue;
        final label = _clean(a.querySelector('strong')?.text) ?? key;
        final number = parseChapterNumber(label) ?? parseChapterNumber(key);
        out.add(
          ChapterInfo(
            key: key,
            numberText: number == null
                ? label
                : 'Chapter ${formatChapterNumber(number)}',
            number: number,
            uploadedAt: DateTime.tryParse(
              a.querySelector('time')?.attributes['datetime'] ?? '',
            ),
          ),
        );
      }
      if (!doc.outerHtml.contains('chapter_page=${n + 1}')) break;
    }
    return out;
  }

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async {
    final doc = await _page('${_seriesUrl(seriesKey)}$chapterKey/');
    final pages = <PageImage>[];
    final seen = <String>{};
    for (final img in doc.querySelectorAll('figure.reader-image img')) {
      final src = _clean(img.attributes['src']);
      if (src == null || !seen.add(src)) continue;
      // The site's reader sends no Referer for these images; neither does shelp.
      pages.add(
        PageImage(
          url: Uri.parse(_base).resolve(src).toString(),
          width: int.tryParse(img.attributes['width'] ?? ''),
          height: int.tryParse(img.attributes['height'] ?? ''),
        ),
      );
    }
    if (pages.isEmpty) throw SourceChanged(id, 'No pages on the chapter page');
    return pages;
  }

  // --- pages ---------------------------------------------------------------

  Future<Paged<SeriesSummary>> _list(Uri url, {required String next}) async {
    final doc = await _page(url.toString());
    final out = <SeriesSummary>[];
    final seen = <String>{};
    for (final card in doc.querySelectorAll('li.manga-card-main')) {
      // Each list is also drawn once as a loading placeholder.
      if (card.classes.contains('route-loading-card')) continue;
      final link = card.querySelector('a.cover-link');
      final key = _lastSegment(link?.attributes['href']);
      final name =
          _clean(link?.attributes['aria-label']) ??
          _clean(card.querySelector('h3')?.text);
      if (key == null || name == null || !seen.add(key)) continue;
      final latest = _clean(card.querySelector('.chapter-line a')?.text);
      out.add(
        SeriesSummary(
          key: key,
          name: name,
          url: _seriesUrl(key),
          coverUrl: _clean(card.querySelector('img')?.attributes['src']),
          type: _clean(card.attributes['data-manga-type'])?.toLowerCase(),
          latestChapterNumber: latest == null
              ? null
              : parseChapterNumber(latest),
        ),
      );
    }
    if (out.isEmpty &&
        doc.querySelector('li.manga-card-main') == null &&
        doc.querySelector('header') == null) {
      throw SourceChanged(id, 'No series list on the page');
    }
    return Paged(items: out, hasMore: doc.outerHtml.contains(next));
  }

  Future<Document> _page(String url) async =>
      html.parse(await _http.getText(id, Uri.parse(url)));

  // --- mapping -------------------------------------------------------------

  static String _seriesUrl(String key) => '$_base/manhua/$key/';

  static String? _lastSegment(String? href) {
    if (href == null) return null;
    final parts = Uri.parse(href).pathSegments.where((s) => s.isNotEmpty);
    return parts.isEmpty ? null : parts.last;
  }

  static String? _clean(String? text) {
    final t = text?.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t == null || t.isEmpty ? null : t;
  }
}
