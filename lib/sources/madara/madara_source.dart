import 'package:html/dom.dart';

import '../../core/html_doc.dart';

import '../../core/chapter_number.dart';
import '../../data/net/source_browser.dart';
import '../../data/net/source_http.dart';
import '../api/exceptions.dart';
import '../api/models.dart';
import '../api/source.dart';

/// What differs between sites built on the Madara template.
class MadaraSite {
  const MadaraSite({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.listPath = 'manga',
    this.seriesPath = 'manga',
    this.searchAllowed = true,
    this.browserOnly = false,
  });

  final String id;
  final String name;

  /// Without a trailing slash.
  final String baseUrl;

  /// The folder of the all-titles listing ("manga", "webtoons", ...).
  final String listPath;

  /// The folder series pages live in ("manga", "serie", ...).
  final String seriesPath;

  /// False when the site's robots.txt asks for its search not to be used.
  final bool searchAllowed;

  /// The site answers plain HTTP with a verification page, so pages go
  /// straight to the browser session instead of being refused first.
  final bool browserOnly;
}

/// Toonily. Studied 2026-12-09. Its robots.txt disallows the search pages, so
/// search is left off.
const toonily = MadaraSite(
  id: 'toonily',
  name: 'Toonily',
  baseUrl: 'https://toonily.com',
  listPath: 'webtoons',
  seriesPath: 'serie',
  searchAllowed: false,
  browserOnly: true,
);

/// Found through MangaUpdates' group directory, checked 2026-12-09.
const manhuaPlus = MadaraSite(
  id: 'manhuaplus',
  name: 'ManhuaPlus',
  baseUrl: 'https://manhuaplus.com',
);

/// A template engine: one implementation for every site built on the Madara
/// WordPress theme, which many scanlation sites use. See docs/SOURCES.md.
///
/// It reads plain server-rendered HTML. Pages are asked for over HTTP first;
/// if the site answers with a verification page, this source reads through
/// the app's browser session from then on, where the user can complete the
/// check. Sites that load their chapter list separately are not covered yet.
class MadaraSource implements Source {
  MadaraSource(
    this.site,
    this._http, {
    this._browser,
    DateTime Function()? clock,
  }) : _needsBrowser = site.browserOnly,
       _now = clock ?? DateTime.now;

  final MadaraSite site;
  final SourceHttp _http;
  final SourceBrowser? _browser;

  /// Set once the site has asked plain HTTP for a verification.
  bool _needsBrowser;

  final DateTime Function() _now;

  /// Pages read in the last moments, by address. Details and the chapter
  /// list come from the same series page; it is loaded once for both.
  final Map<String, ({DateTime at, Future<String> body})> _recent = {};

  static const _reuseFor = Duration(minutes: 2);

  String get _id => site.id;

  @override
  late final SourceInfo info = SourceInfo(
    id: site.id,
    name: site.name,
    baseUrl: site.baseUrl,
    kind: SourceKind.template,
    sections: const {
      CatalogSection.trending,
      CatalogSection.popular,
      CatalogSection.latest,
      CatalogSection.recentlyAdded,
    },
    supportsSearch: site.searchAllowed,
  );

  static const _orders = {
    CatalogSection.trending: 'trending',
    CatalogSection.popular: 'views',
    CatalogSection.latest: 'latest',
    CatalogSection.recentlyAdded: 'new-manga',
  };

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) {
    final page = request.page;
    final path = page > 1
        ? '/${site.listPath}/page/$page/'
        : '/${site.listPath}/';
    return _list(
      Uri.parse('${site.baseUrl}$path')
          .replace(queryParameters: {'m_orderby': _orders[request.section]!}),
      page,
    );
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) {
    if (!site.searchAllowed) {
      throw SourceChanged(_id, 'This source does not allow searching');
    }
    final path = page > 1 ? '/page/$page/' : '/';
    return _list(
      Uri.parse(
        '${site.baseUrl}$path',
      ).replace(queryParameters: {'s': query.trim(), 'post_type': 'wp-manga'}),
      page,
      emptyIsFine: true,
    );
  }

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    final url = _seriesUrl(seriesKey);
    final doc = await _page(url);
    final heading = doc.querySelector('.post-title h1');
    if (heading == null) {
      throw SourceChanged(_id, 'No title on the series page');
    }
    // Badges such as "END" or "HOT" sit inside the heading.
    for (final badge in heading.querySelectorAll('span')) {
      badge.remove();
    }
    final name = _clean(heading.text);
    if (name == null) throw SourceChanged(_id, 'No title on the series page');

    // The facts are rows of heading and content.
    final facts = <String, Element>{};
    for (final row in doc.querySelectorAll('.post-content_item')) {
      final label = _clean(row.querySelector('.summary-heading')?.text);
      final content = row.querySelector('.summary-content');
      if (label != null && content != null) {
        facts[label.toLowerCase()] = content;
      }
    }
    Element? fact(String start) => facts.entries
        .where((e) => e.key.startsWith(start))
        .map((e) => e.value)
        .firstOrNull;
    List<String> links(String selector) => [
      for (final a in doc.querySelectorAll('$selector a')) ?_clean(a.text),
    ];

    final summary = doc
        .querySelectorAll('.summary__content p')
        .map((p) => _clean(p.text))
        .nonNulls
        .join('\n\n');
    final authors = links('.author-content');
    final artists = links('.artist-content');

    return SeriesDetails(
      key: seriesKey,
      name: name,
      url: url,
      alternativeNames: _altNames(fact('alt')?.text, name),
      coverUrl: _image(doc.querySelector('.summary_image img')),
      description: summary.isNotEmpty
          ? summary
          : _clean(doc.querySelector('.summary__content')?.text),
      author: authors.isEmpty ? null : authors.join(', '),
      artist: artists.isEmpty ? null : artists.join(', '),
      type: _clean(fact('type')?.text)?.toLowerCase(),
      status: _clean(fact('status')?.text)?.toLowerCase(),
      genres: links('.genres-content'),
    );
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    final doc = await _page(_seriesUrl(seriesKey));
    final out = <ChapterInfo>[];
    final seen = <String>{};
    for (final li in doc.querySelectorAll('li.wp-manga-chapter')) {
      final a = li.querySelector('a');
      final key = _lastSegment(a?.attributes['href']);
      final label = _clean(a?.text);
      if (key == null || label == null || !seen.add(key)) continue;
      out.add(
        ChapterInfo(
          key: key,
          numberText: label,
          number: parseChapterNumber(label),
          uploadedAt: parseMadaraDate(
            li.querySelector('.chapter-release-date')?.text,
          ),
          locked:
              li.classes.contains('premium-block') ||
              li.classes.contains('premium'),
        ),
      );
    }
    if (out.isEmpty) {
      throw SourceChanged(
        _id,
        doc.querySelector('#manga-chapters-holder') != null
            ? 'This site loads its chapter list separately'
            : 'No chapter list on the series page',
      );
    }
    return out;
  }

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async {
    final doc = await _page('${_seriesUrl(seriesKey)}$chapterKey/');
    final pages = <PageImage>[
      for (final img in doc.querySelectorAll('.reading-content img'))
        if (_image(img) case final url?)
          PageImage(url: url, headers: {'Referer': '${site.baseUrl}/'}),
    ];
    if (pages.isEmpty) throw SourceChanged(_id, 'No pages on the chapter page');
    return pages;
  }

  // --- pages ---------------------------------------------------------------

  Future<Document> _page(String url) async {
    final now = _now();
    _recent.removeWhere((_, r) => now.difference(r.at) > _reuseFor);
    final known = _recent[url];
    if (known != null) {
      try {
        return parseHtml(await known.body);
      } catch (_) {
        // A failed load is not kept; ask again below.
      }
    }
    final body = _fetch(url);
    _recent[url] = (at: now, body: body);
    try {
      return parseHtml(await body);
    } catch (_) {
      _recent.remove(url);
      rethrow;
    }
  }

  Future<String> _fetch(String url) async {
    final uri = Uri.parse(url);
    final browser = _browser;
    if (!_needsBrowser || browser == null) {
      try {
        return await _http.getText(_id, uri);
      } on ChallengeRequired {
        if (browser == null) rethrow;
        _needsBrowser = true;
      }
    }
    return browser.getPage(_id, uri);
  }

  Future<Paged<SeriesSummary>> _list(
    Uri url,
    int page, {
    bool emptyIsFine = false,
  }) async {
    final doc = await _page(url.toString());
    // Listings use one card markup, search results another.
    final cards = doc.querySelectorAll(
      '.page-item-detail, .c-tabs-item__content',
    );
    final out = <SeriesSummary>[];
    final seen = <String>{};
    for (final card in cards) {
      final link = card.querySelector('.post-title a');
      final key = _lastSegment(link?.attributes['href']);
      final name = _clean(link?.text);
      if (key == null || name == null || !seen.add(key)) continue;
      final chapter = _clean(card.querySelector('.chapter a')?.text);
      out.add(
        SeriesSummary(
          key: key,
          name: name,
          url: _seriesUrl(key),
          coverUrl: _image(card.querySelector('img')),
          latestChapterNumber: chapter == null
              ? null
              : parseChapterNumber(chapter),
          latestChapterAt: parseMadaraDate(
            card.querySelector('.post-on')?.text,
          ),
        ),
      );
    }
    if (out.isEmpty && !emptyIsFine && page == 1) {
      throw SourceChanged(_id, 'No titles on the listing page');
    }
    return Paged(
      items: out,
      hasMore: out.isNotEmpty && doc.outerHtml.contains('/page/${page + 1}/'),
    );
  }

  // --- mapping -------------------------------------------------------------

  String _seriesUrl(String key) => '${site.baseUrl}/${site.seriesPath}/$key/';

  static String? _lastSegment(String? href) {
    if (href == null) return null;
    final parts = Uri.parse(href.trim()).pathSegments
        .where((s) => s.isNotEmpty);
    return parts.isEmpty ? null : parts.last;
  }

  /// Images may be lazy-loaded, with the real address in a data attribute.
  String? _image(Element? img) {
    if (img == null) return null;
    for (final attribute in const ['data-src', 'data-lazy-src', 'src']) {
      final value = _clean(img.attributes[attribute]);
      if (value != null && !value.startsWith('data:')) {
        return Uri.parse(site.baseUrl).resolve(value).toString();
      }
    }
    return null;
  }

  static String? _clean(String? text) {
    final t = text?.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// The template lists other names on one line, separated by commas or
  /// semicolons.
  static List<String> _altNames(String? text, String name) {
    final t = _clean(text);
    if (t == null) return const [];
    final seen = <String>{name.toLowerCase()};
    return [
      for (final part in t.split(RegExp(r'\s*[;,|]\s*')))
        if (_clean(part) case final alt?
            when alt.toLowerCase() != 'updating' && seen.add(alt.toLowerCase()))
          alt,
    ];
  }
}

const _monthNumbers = {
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

/// Reads the dates this template prints: "Mar 6, 26" and "March 6, 2026".
/// Relative dates ("2 hours ago") and anything else give null.
DateTime? parseMadaraDate(String? text) {
  if (text == null) return null;
  final m = RegExp(r'([A-Za-z]{3})[a-z]*\.?\s+(\d{1,2}),\s*(\d{2}|\d{4})\b')
      .firstMatch(text);
  if (m == null) return null;
  final month = _monthNumbers[m.group(1)!.toLowerCase()];
  if (month == null) return null;
  var year = int.parse(m.group(3)!);
  if (year < 100) year += 2000;
  return DateTime(year, month, int.parse(m.group(2)!));
}
