import 'dart:isolate';

import 'package:html/parser.dart' as html;

import '../../core/chapter_number.dart';
import '../../data/net/source_browser.dart';
import '../../data/net/source_http.dart';
import '../api/exceptions.dart';
import '../api/models.dart';
import '../api/source.dart';
import 'astro_props.dart';

/// Asura Scans. Behaviour observed on 2026-12-07 and 2026-12-08; see
/// docs/SOURCES.md.
///
/// Listing pages (home, browse, search) load over plain HTTP and embed their
/// data as component props. Chapter pages are only shown to a browser, so they
/// are read through the app's browser session. One chapter page carries both
/// its own images and the whole chapter list of the series.
class AsuraSource implements Source, NewestChapters, RemembersSeries {
  AsuraSource(this._http, {this._browser, DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const id = 'asura';
  static const _base = 'https://asurascans.com';

  final SourceHttp _http;

  /// Null where there is no browser (the command-line check).
  final SourceBrowser? _browser;
  final DateTime Function() _now;

  /// Chapter lists already read, by series slug.
  final Map<String, List<ChapterInfo>> _chapterLists = {};

  /// Series records seen in listings, by slug. Lets [details] answer without
  /// another request for anything the user has just browsed.
  final Map<String, Map<String, Object?>> _seen = {};

  @override
  final SourceInfo info = const SourceInfo(
    id: id,
    name: 'Asura Scans',
    baseUrl: _base,
    sections: {
      CatalogSection.trending,
      CatalogSection.popular,
      CatalogSection.latest,
    },
  );

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) {
    switch (request.section) {
      case CatalogSection.trending:
        return _trending();
      case CatalogSection.popular:
        return _browsePage({'sort': 'popular'}, request.page);
      case CatalogSection.latest:
        return _browsePage({'sort': 'update'}, request.page);
      case CatalogSection.recentlyAdded:
        throw SourceChanged(id, 'Recently added is not offered by this source');
    }
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) =>
      _browsePage({'search': query.trim()}, page);

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    var record = _seen[seriesKey];
    if (record == null || !_full(record)) {
      // The listing search matches on words of the name, so search with the
      // slug's words, then with fewer of them if punctuation got in the way.
      // The first search that finds the series is enough.
      final words = seriesKey.split('-');
      for (final count in {words.length, 3, 2}) {
        if (count > words.length) continue;
        await _browsePage({'search': words.take(count).join(' ')}, 1);
        record = _seen[seriesKey];
        if (record != null && _full(record)) break;
      }
    }
    if (record == null) throw SourceNotFound(id, seriesKey);
    return _toDetails(record);
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    final known = _chapterLists[seriesKey];
    if (known != null && !fresh) return known;

    final record = fresh
        ? await _freshRecord(seriesKey)
        : await _record(seriesKey);
    // Any chapter page lists every chapter, so open one that is free: the
    // newest free chapter the listing mentions, or else the first chapter.
    final preview = _previewChapters(record);
    final free = preview.where((c) => !c.locked).map((c) => c.key);
    final candidates = <String>{if (free.isNotEmpty) free.first, '1', '0'};

    SourceNotFound? notFound;
    for (final chapterKey in candidates) {
      try {
        await _reader(record, chapterKey);
        return _chapterLists[seriesKey]!;
      } on SourceNotFound catch (e) {
        notFound = e;
      }
    }
    throw notFound!;
  }

  /// From the listing search, without a chapter page in the browser.
  @override
  Future<List<ChapterInfo>> newestChapters(String seriesKey) async =>
      _previewChapters(await _freshRecord(seriesKey));

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async {
    final record = await _record(seriesKey);
    // A chapter already known to be locked is not requested at all.
    final listed = [
      ...?_chapterLists[seriesKey],
      ..._previewChapters(record),
    ].where((c) => c.key == chapterKey);
    if (listed.any((c) => c.locked)) {
      throw ChapterLocked(id, 'Chapter $chapterKey');
    }

    final reader = await _reader(record, chapterKey);
    if (reader['isLocked'] == true) {
      throw ChapterLocked(id, 'Chapter $chapterKey');
    }
    final pages = <PageImage>[
      if (reader['pages'] is List)
        for (final p in reader['pages']! as List)
          if (p is Map && _text(p['url']) != null)
            PageImage(
              url: _text(p['url'])!,
              width: (p['width'] as num?)?.toInt(),
              height: (p['height'] as num?)?.toInt(),
              headers: const {'Referer': '$_base/'},
            ),
    ];
    if (pages.isEmpty) {
      if (reader['isPremium'] == true) {
        throw ChapterLocked(id, 'Chapter $chapterKey');
      }
      throw SourceChanged(id, 'Chapter $chapterKey has no pages');
    }
    return pages;
  }

  /// Whether a record is the full one browse and search give, rather than
  /// the thin one on the home page. The site stopped sending other names in
  /// December 2026, so the description tells them apart.
  static bool _full(Map<String, Object?> record) =>
      record['description'] != null || record['alt_titles'] != null;

  /// Takes the series' address from details kept on the phone, so its
  /// chapter pages open without a search first. Never replaces a record the
  /// site gave.
  @override
  void remember(SeriesDetails details) {
    if (_seen.containsKey(details.key)) return;
    final path = Uri.tryParse(details.url)?.path;
    _seen[details.key] = {
      'slug': details.key,
      'title': details.name,
      if (path != null && path.startsWith('/')) 'public_url': path,
    };
  }

  // --- chapter pages -------------------------------------------------------

  /// The listing record of a series, looked up if it has not been seen.
  Future<Map<String, Object?>> _record(String seriesKey) async {
    if (_seen[seriesKey] == null) await details(seriesKey);
    return _seen[seriesKey]!;
  }

  /// The same, asked for again: an older record still calls chapters locked
  /// that have since left early access. The old one is kept if that fails.
  Future<Map<String, Object?>> _freshRecord(String seriesKey) async {
    final old = _seen.remove(seriesKey);
    try {
      return await _record(seriesKey);
    } catch (_) {
      if (old != null) _seen[seriesKey] ??= old;
      rethrow;
    }
  }

  /// Loads one chapter page in the browser session and returns the reader's
  /// data. Also remembers the chapter list it carries.
  Future<Map<String, Object?>> _reader(
    Map<String, Object?> record,
    String chapterKey,
  ) async {
    final slug = record['slug']! as String;
    final url = '${_seriesUrl(record, slug)}/chapter/$chapterKey';
    final browser = _browser;
    if (browser == null) {
      throw ChallengeRequired(
        id,
        url: url,
        detail: 'Chapter pages need the in-app browser',
      );
    }
    final page = await browser.getPage(id, Uri.parse(url));
    final readers = (await _parse(page))['ChapterReader'];
    if (readers == null || readers.isEmpty) {
      throw SourceChanged(id, 'No reader data on the chapter page');
    }
    final reader = readers.first;
    final list = _chapterList(reader['chapterList'], record);
    if (list.isNotEmpty) _chapterLists[slug] = list;
    return reader;
  }

  List<ChapterInfo> _chapterList(Object? list, Map<String, Object?> record) {
    if (list is! List) return const [];
    // The chapter list does not say which chapters are still in early access
    // or when they came out; the listing does, for the newest few.
    final preview = {for (final c in _previewChapters(record)) c.key: c};
    final out = <ChapterInfo>[];
    final seen = <String>{};
    for (final c in list) {
      if (c is! Map) continue;
      final number = (c['number'] as num?)?.toDouble();
      if (number == null) continue;
      final key = formatChapterNumber(number);
      if (!seen.add(key)) continue;
      final known = preview[key];
      out.add(
        ChapterInfo(
          key: key,
          numberText: 'Chapter $key',
          number: number,
          name: _text(c['title']) ?? known?.name,
          uploadedAt:
              _realDate(c['published_at']) ??
              _realDate(c['created_at']) ??
              known?.uploadedAt,
          locked: c['is_premium'] == true || (known?.locked ?? false),
        ),
      );
    }
    return out;
  }

  // --- listing pages -------------------------------------------------------

  Future<Paged<SeriesSummary>> _trending() async {
    final islands = await _islands(Uri.parse('$_base/'));
    final sections = islands['TrendingSection'] ?? const [];
    // The home page has one trending block for comics and one for novels.
    final comics = sections.where(
      (s) =>
          !'${s['allHref']}'.contains('novel') &&
          !'${s['title']}'.toLowerCase().contains('novel'),
    );
    if (comics.isEmpty) {
      throw SourceChanged(id, 'No trending comics block on the home page');
    }
    final items = _records(comics.first['items']);
    return Paged(items: items.map(_toSummary).toList(), hasMore: false);
  }

  Future<Paged<SeriesSummary>> _browsePage(
    Map<String, String> query,
    int page,
  ) async {
    final url = Uri.parse('$_base/browse')
        .replace(queryParameters: {...query, if (page > 1) 'page': '$page'});
    final islands = await _islands(url);
    final filters = islands['BrowseFilters'];
    if (filters == null || filters.isEmpty) {
      throw SourceChanged(id, 'No series data on the browse page');
    }
    final data = filters.first;
    final items = _records(data['initialSeries']);
    final current = (data['initialCurrentPage'] as num?)?.toInt() ?? page;
    final total = (data['initialTotalPages'] as num?)?.toInt() ?? current;
    return Paged(
      items: items.map(_toSummary).toList(),
      hasMore: current < total,
    );
  }

  Future<Map<String, List<Map<String, Object?>>>> _islands(Uri url) async {
    final page = await _http.getText(id, url);
    return _parse(page);
  }

  /// Large pages (the home page is about 1 MB) are read on another thread,
  /// so the screen does not stutter meanwhile.
  static Future<Map<String, List<Map<String, Object?>>>> _parse(
    String page,
  ) async => page.length < 200 * 1024
      ? readAstroIslands(page)
      : Isolate.run(() => readAstroIslands(page));

  /// Keeps only well-formed series records, and remembers them.
  List<Map<String, Object?>> _records(Object? list) {
    final out = <Map<String, Object?>>[];
    if (list is! List) return out;
    for (final item in list) {
      if (item is! Map<String, Object?>) continue;
      final slug = item['slug'];
      final title = item['title'];
      if (slug is! String || title is! String || slug.isEmpty) continue;
      // A fuller record (from browse) is not replaced by a thinner one.
      final known = _seen[slug];
      if (known == null || _full(item) || !_full(known)) _seen[slug] = item;
      out.add(item);
    }
    return out;
  }

  // --- mapping -------------------------------------------------------------

  String _seriesUrl(Map<String, Object?>? record, String slug) {
    final path = record?['public_url'];
    return path is String && path.startsWith('/')
        ? '$_base$path'
        : '$_base/comics/$slug';
  }

  SeriesSummary _toSummary(Map<String, Object?> r) {
    final slug = r['slug']! as String;
    final preview = _previewChapters(r);
    return SeriesSummary(
      key: slug,
      name: (r['title']! as String).trim(),
      url: _seriesUrl(r, slug),
      coverUrl: _text(r['cover']) ?? _text(r['cover_url']),
      alternativeNames: _names(r['alt_titles']),
      author: _text(r['author']),
      type: _text(r['type']),
      status: _text(r['status']),
      chapterCount: (r['chapter_count'] as num?)?.toInt(),
      latestChapterNumber:
          (r['latest_chapter_number'] as num?)?.toDouble() ??
          (preview.isEmpty ? null : preview.first.number),
      latestChapterAt: _date(r['last_chapter_at']),
    );
  }

  SeriesDetails _toDetails(Map<String, Object?> r) {
    final slug = r['slug']! as String;
    final description = _text(r['description']);
    return SeriesDetails(
      key: slug,
      name: (r['title']! as String).trim(),
      url: _seriesUrl(r, slug),
      alternativeNames: _names(r['alt_titles']),
      coverUrl: _text(r['cover']) ?? _text(r['cover_url']),
      description: description == null
          ? null
          : html.parseFragment(description).text?.trim(),
      author: _text(r['author']),
      artist: _text(r['artist']),
      type: _text(r['type']),
      status: _text(r['status']),
      genres: [
        if (r['genres'] is List)
          for (final g in r['genres']! as List)
            if (g is Map && g['name'] is String) g['name'] as String,
      ],
      chapterCount: (r['chapter_count'] as num?)?.toInt(),
      previewChapters: _previewChapters(r),
    );
  }

  List<ChapterInfo> _previewChapters(Map<String, Object?> r) {
    final list = r['latest_chapters'];
    if (list is! List) return const [];
    final now = _now();
    final out = <ChapterInfo>[];
    for (final c in list) {
      if (c is! Map) continue;
      final number = (c['number'] as num?)?.toDouble();
      if (number == null) continue;
      final earlyUntil = _date(c['early_access_until']);
      out.add(
        ChapterInfo(
          key: formatChapterNumber(number),
          numberText: 'Chapter ${formatChapterNumber(number)}',
          number: number,
          name: _text(c['title']),
          uploadedAt: _date(c['published_at']),
          locked:
              c['is_premium'] == true ||
              (earlyUntil != null && earlyUntil.isAfter(now)),
        ),
      );
    }
    return out;
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  /// The site fills unknown dates with year 1; those are not dates.
  static DateTime? _realDate(Object? value) {
    final date = _date(value);
    return date == null || date.year < 2000 ? null : date;
  }

  static List<String> _names(Object? value) => [
    if (value is List)
      for (final name in value)
        if (name is String && name.trim().isNotEmpty) name.trim(),
  ];
}
