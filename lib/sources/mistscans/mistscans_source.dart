import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

import '../../core/chapter_number.dart';
import '../../data/net/source_browser.dart';
import '../api/exceptions.dart';
import '../api/models.dart';
import '../api/source.dart';

/// Mist Scans. Studied 2026-12-09 from pages the user saved in a browser;
/// see docs/SOURCES.md.
///
/// Every page sits behind a verification check, so everything is read
/// through the app's browser session, where the user completes the check
/// once. The series page's chapter list is filled in by the site's own
/// script after loading, so that page is read once the list has appeared.
class MistScansSource implements Source {
  MistScansSource(this._browser);

  static const id = 'mistscans';
  static const _base = 'https://mistscans.org';
  static const _imageHeaders = {'Referer': '$_base/'};

  /// A chapter link inside the series page's chapter list.
  static const _chapterLink = '#chapters-list a[href*="-chapter-"]';

  final SourceBrowser _browser;

  @override
  final SourceInfo info = const SourceInfo(
    id: id,
    name: 'Mist Scans',
    baseUrl: _base,
    sections: {CatalogSection.latest},
    // Its search results are drawn by script and have not been studied yet.
    supportsSearch: false,
  );

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) async {
    if (request.section != CatalogSection.latest) {
      throw SourceChanged(id, '${request.section.name} is not offered');
    }
    final page = request.page;
    final doc = await _page(
      page > 1
          ? '$_base/recently-updated?page=$page'
          : '$_base/recently-updated',
    );
    final out = <SeriesSummary>[];
    final seen = <String>{};
    for (final card in doc.querySelectorAll('article.ru-card')) {
      final link = card.querySelector('.ru-title a');
      final key = _slug(link?.attributes['href']);
      final name = _clean(link?.text);
      if (key == null || name == null || !seen.add(key)) continue;
      final img = card.querySelector('img');
      final latest =
          _clean(card.querySelector('.ru-row')?.attributes['data-ch-label']) ??
          _clean(card.querySelector('.ru-ch')?.text);
      out.add(
        SeriesSummary(
          key: key,
          name: name,
          url: '$_base/$key',
          coverUrl: _clean(img?.attributes['data-src']),
          latestChapterNumber: latest == null
              ? null
              : parseChapterNumber(latest),
        ),
      );
    }
    if (out.isEmpty && doc.querySelector('article.ru-card') == null) {
      throw SourceChanged(id, 'No series list on the page');
    }
    return Paged(
      items: out,
      hasMore: doc.outerHtml.contains('recently-updated?page=${page + 1}'),
    );
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) async =>
      throw SourceChanged(id, 'Search is not offered');

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    final doc = await _page('$_base/$seriesKey');
    final book = _book(doc);
    final name = _clean(book?['name'] as String?);
    if (name == null) throw SourceChanged(id, 'No series data on the page');
    final author = book?['author'];
    return SeriesDetails(
      key: seriesKey,
      name: name,
      url: '$_base/$seriesKey',
      coverUrl: _clean(book?['image'] as String?),
      description: _clean(book?['description'] as String?, keepLines: true),
      author: author is Map ? _clean(author['name'] as String?) : null,
      genres: [
        for (final g in (book?['genre'] as List?) ?? const [])
          if (g is String && g.trim().isNotEmpty) g.trim(),
      ],
      status: _fact(doc, 'Status')?.toLowerCase(),
      type: _fact(doc, 'Type')?.toLowerCase(),
    );
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    final doc = await _page('$_base/$seriesKey', waitFor: _chapterLink);
    final list = doc.querySelector('#chapters-list');
    if (list == null) throw SourceChanged(id, 'No chapter list on the page');
    final out = <ChapterInfo>[];
    final seen = <String>{};
    for (final a in list.querySelectorAll('a[href]')) {
      final key = _slug(a.attributes['href']);
      if (key == null ||
          !key.startsWith('$seriesKey-chapter-') ||
          !seen.add(key)) {
        continue;
      }
      final label =
          _clean(a.attributes['data-ch-label']) ??
          _clean(a.querySelector('.ru-ch, .ch-title, .ch-label')?.text) ??
          _labelFromKey(key, seriesKey);
      final number =
          parseChapterNumber(label) ??
          parseChapterNumber(_labelFromKey(key, seriesKey));
      final classes = a.className.toLowerCase();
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
          locked:
              a.attributes['data-ch-locked'] == '1' ||
              classes.contains('paid') ||
              classes.contains('locked'),
        ),
      );
    }
    if (out.isEmpty) {
      // The list did not appear: the site's script failed or changed.
      throw SourceChanged(id, 'The chapter list did not load');
    }
    return out;
  }

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async {
    final doc = await _page('$_base/$chapterKey');
    final raw = doc.querySelector('script#chapter-offline-data')?.text;
    if (raw == null) throw SourceChanged(id, 'No reader data on the page');
    final Object? data;
    try {
      data = jsonDecode(raw);
    } on FormatException {
      throw SourceChanged(id, 'Unreadable reader data');
    }
    if (data is! Map) throw SourceChanged(id, 'Unreadable reader data');
    final pages = data['pages'];
    if (data['locked'] == true || pages is! List || pages.isEmpty) {
      if (data['locked'] == true || (data['coins'] as num? ?? 0) > 0) {
        throw ChapterLocked(id);
      }
      throw SourceChanged(id, 'No pages in the reader data');
    }
    return [
      for (final p in pages)
        if (p is String && p.isNotEmpty)
          PageImage(url: p, headers: _imageHeaders),
    ];
  }

  // --- pages ---------------------------------------------------------------

  Future<Document> _page(String url, {String? waitFor}) async =>
      html.parse(await _browser.getPage(id, Uri.parse(url), waitFor: waitFor));

  // --- mapping -------------------------------------------------------------

  /// The `Book` entry of the page's structured data.
  static Map<String, Object?>? _book(Document doc) {
    for (final s in doc.querySelectorAll(
      'script[type="application/ld+json"]',
    )) {
      try {
        final data = jsonDecode(s.text);
        final graph = data is Map ? (data['@graph'] ?? [data]) : data;
        if (graph is! List) continue;
        for (final o in graph) {
          if (o is Map<String, Object?> && o['@type'] == 'Book') return o;
        }
      } on FormatException {
        continue;
      }
    }
    return null;
  }

  /// The value shown under a small label such as "Status" or "Type".
  static String? _fact(Document doc, String label) {
    for (final el in doc.querySelectorAll('div')) {
      if (el.children.isEmpty && el.text.trim() == label) {
        final value = _clean(el.nextElementSibling?.text);
        if (value != null) return value;
      }
    }
    return null;
  }

  static String? _slug(String? href) {
    if (href == null) return null;
    final path = Uri.parse(href).pathSegments.where((s) => s.isNotEmpty);
    return path.length == 1 ? path.single : null;
  }

  /// "solo-ex-rank-summoner-chapter-12-5" -> "Chapter 12-5".
  static String _labelFromKey(String key, String seriesKey) =>
      'Chapter ${key.substring('$seriesKey-chapter-'.length)}';

  static String? _clean(String? text, {bool keepLines = false}) {
    if (text == null) return null;
    final t = keepLines
        ? text
              .split('\n')
              .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
              .join('\n')
              .replaceAll(RegExp(r'\n{3,}'), '\n\n')
              .trim()
        : text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.isEmpty ? null : t;
  }
}
