import '../../core/chapter_number.dart';
import '../../core/plain_text.dart';
import '../../data/net/source_http.dart';
import '../api/exceptions.dart';
import '../api/models.dart';
import '../api/source.dart';
import '../common/embedded_data.dart';

/// Vortex Scans. Behaviour observed on 2026-12-09; see docs/SOURCES.md.
///
/// Pages are server-rendered and carry their data as JavaScript object
/// literals for the site's scripts: the series list, the whole chapter list
/// with lock flags, and each chapter's page images with their sizes. The
/// site's `/api/` is closed to automated clients by its robots rules, so it
/// is not used.
class VortexSource implements Source {
  VortexSource(this._http);

  static const id = 'vortex';
  static const _base = 'https://vortexscans.org';
  static const _imageHeaders = {'Referer': '$_base/'};

  final SourceHttp _http;

  @override
  final SourceInfo info = const SourceInfo(
    id: id,
    name: 'Vortex Scans',
    baseUrl: _base,
    sections: {CatalogSection.popular, CatalogSection.latest},
  );

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) async {
    switch (request.section) {
      case CatalogSection.latest:
        return _list({}, request.page);
      case CatalogSection.popular:
        return _list({'sortBy': 'popular'}, request.page);
      case CatalogSection.trending:
      case CatalogSection.recentlyAdded:
        throw SourceChanged(id, '${request.section.name} is not offered');
    }
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) =>
      _list({'searchTerm': query.trim()}, page);

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    final page = await _get(_seriesUrl(seriesKey));
    final post = _post(page, seriesKey);
    final name = jsStringField(post, 'postTitle');
    if (name == null) throw SourceChanged(id, 'No series data on the page');

    final genresAt = post.indexOf('genres:');
    final genres = <String>[];
    if (genresAt >= 0) {
      final end = post.indexOf(']', genresAt);
      final list = post.substring(genresAt, end < 0 ? post.length : end);
      for (final m in RegExp(r'name:"((?:[^"\\]|\\.)*)"').allMatches(list)) {
        genres.add(unescapeJs(m.group(1)!).replaceAll('_', ' '));
      }
    }

    return SeriesDetails(
      key: seriesKey,
      name: name,
      url: _seriesUrl(seriesKey),
      alternativeNames: _altNames(
        jsStringField(post, 'alternativeTitles'),
        name,
      ),
      coverUrl: _blankToNull(jsStringField(post, 'featuredImage')),
      // Some descriptions are stored as HTML, pasted with their markup.
      description: _blankToNull(
        plainText(jsStringField(post, 'postContent') ?? ''),
      ),
      author: _blankToNull(jsStringField(post, 'author')),
      artist: _blankToNull(jsStringField(post, 'artist')),
      type: jsStringField(post, 'seriesType')?.toLowerCase(),
      status: jsStringField(post, 'seriesStatus')?.toLowerCase(),
      genres: genres,
    );
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    final page = await _get(_seriesUrl(seriesKey));
    const marker = 'initialChapters:';
    final start = page.indexOf(marker);
    if (start < 0) throw SourceChanged(id, 'No chapter list on the page');

    final out = <ChapterInfo>[];
    final seen = <String>{};
    // The list is one array of flat objects: `$R[1]=[$R[2]={…},$R[3]={…}]`.
    // Read objects for as long as only that glue separates them.
    var previousEnd = start + marker.length;
    for (final m in _chapterObject.allMatches(page, previousEnd)) {
      final glue = page
          .substring(previousEnd, m.start)
          .replaceAll(RegExp(r'\$R\[\d+\]'), '');
      if (glue != '=[=' && glue != ',=') break;
      previousEnd = m.end;
      final rest = m.group(4)!;
      final key = m.group(1)!;
      if (!seen.add(key)) continue;
      final number = double.tryParse(m.group(2)!);
      final title = _blankToNull(unescapeJs(m.group(3)!));
      out.add(
        ChapterInfo(
          key: key,
          numberText: number == null
              ? (title ?? key)
              : 'Chapter ${formatChapterNumber(number)}',
          number: number,
          name: title,
          uploadedAt: DateTime.tryParse(jsStringField(rest, 'createdAt') ?? ''),
          locked: _isLocked(rest),
        ),
      );
    }
    return out;
  }

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async {
    final page = await _get('${_seriesUrl(seriesKey)}/$chapterKey');
    final byOrder = <int, PageImage>{};
    for (final m in _pageObject.allMatches(page)) {
      final order = int.parse(m.group(2)!);
      byOrder.putIfAbsent(
        order,
        () => PageImage(
          url: unescapeJs(m.group(1)!),
          width: int.tryParse(m.group(3)!),
          height: int.tryParse(m.group(4)!),
          headers: _imageHeaders,
        ),
      );
    }
    if (byOrder.isEmpty) {
      final chapter = RegExp(
        'slug:"${RegExp.escape(chapterKey)}",number:[^{}]*',
      ).firstMatch(page);
      if (chapter != null && _isLocked(chapter.group(0)!)) {
        throw ChapterLocked(id);
      }
      throw SourceChanged(id, 'No pages on the chapter page');
    }
    final orders = byOrder.keys.toList()..sort();
    return [for (final o in orders) byOrder[o]!];
  }

  // --- pages ---------------------------------------------------------------

  Future<Paged<SeriesSummary>> _list(
    Map<String, String> query,
    int page,
  ) async {
    final params = {...query, if (page > 1) 'page': '$page'};
    final base = Uri.parse('$_base/series');
    final url = params.isEmpty ? base : base.replace(queryParameters: params);
    final html = await _get(url.toString());
    final start = html.indexOf('initialPosts:');
    if (start < 0) throw SourceChanged(id, 'No series list on the page');

    final matches = _postStart.allMatches(html, start).toList();
    final out = <SeriesSummary>[];
    final seen = <String>{};
    for (var i = 0; i < matches.length; i++) {
      final m = matches[i];
      final end = i + 1 < matches.length ? matches[i + 1].start : html.length;
      final body = html.substring(m.start, end);
      final key = unescapeJs(m.group(1)!);
      final type = jsStringField(body, 'seriesType')?.toLowerCase();
      if (type != null && type.contains('novel')) continue;
      if (!seen.add(key)) continue;
      final chaptersAt = body.indexOf('chapters:');
      out.add(
        SeriesSummary(
          key: key,
          name: unescapeJs(m.group(2)!),
          url: _seriesUrl(key),
          coverUrl: _blankToNull(jsStringField(body, 'featuredImage')),
          type: type,
          status: jsStringField(body, 'seriesStatus')?.toLowerCase(),
          latestChapterNumber: chaptersAt < 0
              ? null
              : jsNumberField(body.substring(chaptersAt), 'number')?.toDouble(),
        ),
      );
    }
    return Paged(
      items: out,
      hasMore: RegExp('[?&;]page=${page + 1}(?![0-9])').hasMatch(html),
    );
  }

  Future<String> _get(String url) => _http.getText(id, Uri.parse(url));

  // --- mapping -------------------------------------------------------------

  static final _postStart = RegExp(
    r'slug:"((?:[^"\\]|\\.)*)",postTitle:"((?:[^"\\]|\\.)*)"',
  );

  static final _chapterObject = RegExp(
    r'\{id:\d+,slug:"((?:[^"\\]|\\.)*)",number:(-?[0-9.]+),'
    r'title:"((?:[^"\\]|\\.)*)"([^{}]*)\}',
  );

  static final _pageObject = RegExp(
    r'\{id:\d+,url:"((?:[^"\\]|\\.)*)",order:(\d+),'
    r'width:([^,}]+),height:([^,}]+)',
  );

  static String _seriesUrl(String key) => '$_base/series/$key';

  /// The series' own data object on its page, up to the next object of the
  /// same kind.
  static String _post(String html, String key) {
    final at = html.indexOf('slug:"$key",postTitle:');
    if (at < 0) return '';
    final next = _postStart.allMatches(html, at + 1).firstOrNull;
    return html.substring(at, next?.start ?? html.length);
  }

  static bool _isLocked(String body) =>
      jsBoolField(body, 'isLocked') == true ||
      jsBoolField(body, 'isPermanentlyLocked') == true;

  static String? _blankToNull(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// Other names are separated by "•" or " / ", and repeat.
  static List<String> _altNames(String? text, String name) {
    if (text == null) return const [];
    final seen = <String>{name};
    return [
      for (final part in text.split(RegExp(r'\s*•\s*|\s+/\s+')))
        if (_blankToNull(part) case final alt? when seen.add(alt)) alt,
    ];
  }
}
