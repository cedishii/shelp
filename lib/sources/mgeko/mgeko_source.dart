import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

import '../../core/html_doc.dart';

import '../../data/net/source_http.dart';
import '../api/exceptions.dart';
import '../api/models.dart';
import '../api/source.dart';

/// Mgeko. Behaviour observed on 2026-12-09; see docs/SOURCES.md.
///
/// Every page is plain server-rendered HTML that loads over HTTP, so nothing
/// here needs the browser session.
class MgekoSource implements Source {
  MgekoSource(this._http);

  static const id = 'mgeko';
  static const _base = 'https://www.mgeko.cc';

  final SourceHttp _http;

  @override
  final SourceInfo info = const SourceInfo(
    id: id,
    name: 'Mgeko',
    baseUrl: _base,
    sections: {
      CatalogSection.trending,
      CatalogSection.popular,
      CatalogSection.latest,
    },
  );

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) async {
    // Each list is one long page; there is no second.
    if (request.page > 1) return const Paged(items: [], hasMore: false);
    switch (request.section) {
      case CatalogSection.latest:
        return Paged(items: (await _catalog()).latest, hasMore: false);
      case CatalogSection.popular:
        return Paged(items: (await _catalog()).hot, hasMore: false);
      case CatalogSection.trending:
        // The most viewed of the last half hour, from the feed the updates
        // page's own script reads.
        final json = _json(
          await _http.getText(id, Uri.parse('$_base/jumbo/manga/trending/')),
        );
        final books = json is Map ? json['books'] : null;
        if (books is! List) {
          throw SourceChanged(id, 'No trending list in the trending feed');
        }
        return Paged(items: _books(books), hasMore: false);
      case CatalogSection.recentlyAdded:
        throw SourceChanged(id, 'Recently added is not offered by this source');
    }
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) async {
    final url = Uri.parse('$_base/search/')
        .replace(queryParameters: {'search': query.trim()});
    final doc = await _page(url.toString());
    // No results is an ordinary answer here, not a changed page.
    return Paged(
      items: _summaries(doc.querySelectorAll('li.novel-item')),
      hasMore: false,
    );
  }

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    final url = _seriesUrl(seriesKey);
    final doc = await _page(url);
    final name = _clean(doc.querySelector('h1.novel-title')?.text);
    if (name == null) throw SourceChanged(id, 'No title on the series page');

    final genres = <String>[];
    String? type;
    for (final a in doc.querySelectorAll('.categories a')) {
      final label = _clean(a.text);
      if (label == null) continue;
      // The site files the kind of comic among the genres.
      if (const {'manhwa', 'manhua', 'manga'}.contains(label.toLowerCase())) {
        type ??= label.toLowerCase();
      } else {
        genres.add(label);
      }
    }

    final status = _clean(
      doc
          .querySelector(
            '.header-stats strong.ongoing, .header-stats strong.completed',
          )
          ?.text,
    );

    return SeriesDetails(
      key: seriesKey,
      name: name,
      url: url,
      alternativeNames: _altNames(
        doc.querySelector('.alternative-title')?.text,
        name,
      ),
      coverUrl: _image(doc.querySelector('figure.cover img')),
      description: _description(doc.querySelector('.description')),
      author: _author(doc.querySelector('[itemprop="author"]')?.text),
      type: type,
      status: status?.toLowerCase(),
      genres: genres,
    );
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    final doc = await _page('${_seriesUrl(seriesKey)}all-chapters/');
    final out = <ChapterInfo>[];
    final seen = <String>{};
    for (final a in doc.querySelectorAll('ul.chapter-list li a')) {
      final key = _lastSegment(a.attributes['href']);
      if (key == null || !seen.add(key)) continue;
      final label = _clean(a.querySelector('.chapter-title')?.text) ?? key;
      final number = mgekoChapterNumber(label);
      out.add(
        ChapterInfo(
          key: key,
          numberText: number == null
              ? label
              : 'Chapter ${_formatNumber(number)}',
          number: number,
          uploadedAt: parseMgekoDate(
            a.querySelector('time')?.attributes['datetime'],
          ),
        ),
      );
    }
    if (out.isEmpty && doc.querySelector('ul.chapter-list') == null) {
      throw SourceChanged(id, 'No chapter list on the chapters page');
    }
    return out;
  }

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async {
    final doc = await _page('$_base/reader/en/$chapterKey/');
    final pages = <PageImage>[
      for (final img in doc.querySelectorAll('#chapter-reader img'))
        if (_image(img) case final url?)
          PageImage(url: url, headers: const {'Referer': '$_base/'}),
    ];
    if (pages.isEmpty) {
      throw SourceChanged(id, 'No pages on the reader page');
    }
    return pages;
  }

  // --- pages ---------------------------------------------------------------

  /// The updates page, read once for both of its lists.
  ({
    DateTime at,
    Future<({List<SeriesSummary> latest, List<SeriesSummary> hot})> lists,
  })?
  _recent;

  /// The updates page carries its whole catalog as data for its script
  /// (since December 2026): the latest updates, and the hot list as ids of
  /// those. Latest and popular are both read from it, so it is asked for
  /// once when both are wanted.
  Future<({List<SeriesSummary> latest, List<SeriesSummary> hot})> _catalog() {
    final recent = _recent;
    final now = DateTime.now();
    if (recent != null && now.difference(recent.at) < _reuseFor) {
      return recent.lists;
    }
    final lists = _readCatalog();
    _recent = (at: now, lists: lists);
    // A failed read is not kept: the next one asks again.
    lists.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_recent?.lists, lists)) _recent = null;
      },
    );
    return lists;
  }

  static const _reuseFor = Duration(minutes: 2);

  static final _updatesData = RegExp(
    r'<script[^>]*id="updates-data"[^>]*>([\s\S]*?)</script>',
  );

  Future<({List<SeriesSummary> latest, List<SeriesSummary> hot})>
  _readCatalog() async {
    final page = await _http.getText(id, Uri.parse('$_base/jumbo/manga/'));
    final data = _json(_updatesData.firstMatch(page)?.group(1));
    final books = data is Map ? data['books'] : null;
    if (books is! List) {
      throw SourceChanged(id, 'No list on the updates page');
    }
    final byId = {
      for (final b in books)
        if (b is Map && b['id'] != null) b['id']: b,
    };
    final hot = (data as Map)['hot'];
    return (
      latest: _books(books),
      hot: _books([
        if (hot is List)
          for (final h in hot) ?byId[h],
      ]),
    );
  }

  static Object? _json(String? text) {
    if (text == null) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  /// Series from the site's own data, as the updates page and the trending
  /// feed write them.
  List<SeriesSummary> _books(List<Object?> books) {
    final out = <SeriesSummary>[];
    final seen = <String>{};
    for (final b in books) {
      if (b is! Map) continue;
      final key = _clean(b['slug']?.toString());
      final name = _clean(b['title']?.toString());
      if (key == null || name == null || !seen.add(key)) continue;
      final chapter = _clean(b['ch']?.toString());
      final cover = _clean(b['cover']?.toString());
      out.add(
        SeriesSummary(
          key: key,
          name: name,
          url: _seriesUrl(key),
          coverUrl: cover == null
              ? null
              : Uri.parse(_base).resolve(cover).toString(),
          type: _clean(b['kind']?.toString())?.toLowerCase(),
          latestChapterNumber: chapter == null
              ? null
              : double.tryParse(chapter),
        ),
      );
    }
    return out;
  }

  Future<Document> _page(String url) async =>
      parseHtml(await _http.getText(id, Uri.parse(url)));

  List<SeriesSummary> _summaries(List<Element> items) {
    final out = <SeriesSummary>[];
    final seen = <String>{};
    for (final item in items) {
      final link = item.querySelector('a[href*="/manga/"]');
      final key = _lastSegment(link?.attributes['href']);
      final name =
          _clean(link?.attributes['title']) ??
          _clean(item.querySelector('.novel-title')?.text);
      if (key == null || name == null || !seen.add(key)) continue;

      // Listings show the newest chapter; search shows "Chapters <newest>".
      final chapter =
          _clean(item.querySelector('.chapter-title')?.text) ??
          _clean(item.querySelector('.novel-stats strong')?.text);
      out.add(
        SeriesSummary(
          key: key,
          name: name,
          url: _seriesUrl(key),
          coverUrl: _image(item.querySelector('img')),
          author: _author(item.querySelector('h6')?.text),
          latestChapterNumber: chapter == null
              ? null
              : mgekoChapterNumber(chapter),
        ),
      );
    }
    return out;
  }

  // --- mapping -------------------------------------------------------------

  static String _seriesUrl(String key) => '$_base/manga/$key/';

  static String? _lastSegment(String? href) {
    if (href == null) return null;
    final parts = Uri.parse(href).pathSegments.where((s) => s.isNotEmpty);
    return parts.isEmpty ? null : parts.last;
  }

  /// Covers are lazy-loaded: the real address is in `data-src`.
  static String? _image(Element? img) {
    final lazy = _clean(img?.attributes['data-src']);
    if (lazy != null) return Uri.parse(_base).resolve(lazy).toString();
    final src = _clean(img?.attributes['src']);
    if (src == null ||
        src.contains('placeholder') ||
        src.contains('loading.gif')) {
      return null;
    }
    return Uri.parse(_base).resolve(src).toString();
  }

  static String? _clean(String? text) {
    final t = text?.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// "Author(S): Name" in search; "Updating" means the site does not know.
  static String? _author(String? text) {
    final t = _clean(
      text?.replaceFirst(RegExp(r'^\s*Author\(s\):', caseSensitive: false), ''),
    );
    return t == null || t.toLowerCase() == 'updating' ? null : t;
  }

  /// Other names are written on one line. They are split only on separators
  /// that do not occur inside names; a comma is kept, since names contain it.
  static List<String> _altNames(String? text, String name) {
    final t = _clean(text);
    if (t == null) return const [];
    return [
      for (final part in t.split(RegExp(r'\s*[;|]\s*|\s+/\s+')))
        if (_clean(part) case final alt?
            when alt != name && alt.toLowerCase() != 'updating')
          alt,
    ];
  }

  /// The site puts a stock sentence before the real summary.
  static String? _description(Element? element) {
    if (element == null) return null;
    final text = element.innerHtml.replaceAll(
      RegExp(r'<br\s*/?>', caseSensitive: false),
      '\n',
    );
    var plain = html.parseFragment(text).text ?? '';
    const marker = 'The Summary is';
    final at = plain.indexOf(marker);
    if (at >= 0) plain = plain.substring(at + marker.length);
    plain = plain
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return plain.isEmpty ? null : plain;
  }

  static String _formatNumber(double n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();
}

/// Reads the number from Mgeko's chapter labels: "85-eng-li", "12-5-eng-li",
/// "Chapter 7-eng-li", "Chapters 1-eng-li". Null when there is none.
double? mgekoChapterNumber(String label) {
  // A number, then optionally a decimal part written with a dash or a dot.
  // What follows ("-eng-li", "-s2-start", ".asura") is not part of the number.
  final m = RegExp(r'(?:^|\s)(\d+)(?:[-.](\d+)(?=-|\s|$))?')
      .firstMatch(label.trim().toLowerCase());
  if (m == null) return null;
  return double.tryParse(
    m.group(2) == null ? m.group(1)! : '${m.group(1)}.${m.group(2)}',
  );
}

const _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

/// Reads dates written as "Dec. 6, 2026, 7:55 a.m." (also "March 3, 2026,
/// noon" and "7 p.m."). The site does not state a time zone; the time is kept
/// as written. Null when the text is not a date.
DateTime? parseMgekoDate(String? text) {
  if (text == null) return null;
  final m = RegExp(
    r'([A-Za-z]{3})[a-z]*\.?\s+(\d{1,2}),\s*(\d{4})(?:,\s*(.+))?',
  ).firstMatch(text.trim());
  if (m == null) return null;
  final month = _months[m.group(1)!.toLowerCase()];
  if (month == null) return null;

  var hour = 0, minute = 0;
  final time = m.group(4)?.trim().toLowerCase();
  if (time == 'noon') {
    hour = 12;
  } else if (time != null && time != 'midnight') {
    final t = RegExp(r'^(\d{1,2})(?::(\d{2}))?\s*([ap])\.?m\.?$')
        .firstMatch(time);
    if (t != null) {
      hour = int.parse(t.group(1)!) % 12 + (t.group(3) == 'p' ? 12 : 0);
      minute = int.parse(t.group(2) ?? '0');
    }
  }
  return DateTime(
    int.parse(m.group(3)!),
    month,
    int.parse(m.group(2)!),
    hour,
    minute,
  );
}
