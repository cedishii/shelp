import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/net/source_browser.dart';
import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/asura/asura_source.dart';
import 'package:shelp/sources/asura/astro_props.dart';

// The pages below are built here with invented series, in the same shape the
// site uses: an <astro-island> per component, its data in a `props` attribute
// where every value is written as a [type, value] pair.

Object? enc(Object? value) {
  if (value is Map) {
    return [
      0,
      {for (final e in value.entries) e.key: enc(e.value)},
    ];
  }
  if (value is List) return [1, value.map(enc).toList()];
  return [0, value];
}

String island(String component, Map<String, Object?> props) {
  final encoded = {for (final e in props.entries) e.key: enc(e.value)};
  final attr = const HtmlEscape(HtmlEscapeMode.attribute)
      .convert(jsonEncode(encoded));
  return '<astro-island uid="x" component-url="/_astro/$component.Ab12Cd.js" '
      'props="$attr" client="load"></astro-island>';
}

String page(List<String> islands) =>
    '<!doctype html><html><body>${islands.join('\n')}</body></html>';

Map<String, Object?> series(String slug, String title, {bool full = true}) => {
  'id': slug.hashCode,
  'slug': slug,
  'title': title,
  if (full) 'alt_titles': ['$title (Other Name)', '다른 이름'],
  if (full) 'description': '<p>First line.</p><p>Second &amp; last.</p>',
  full ? 'cover' : 'cover_url': 'https://img.test/$slug.webp',
  'status': 'ongoing',
  'type': 'manhwa',
  if (full) 'author': 'Sample Author',
  if (full) 'artist': 'Sample Studio',
  'chapter_count': 40,
  'last_chapter_at': '2026-12-05T18:00:00Z',
  'public_url': '/comics/$slug-a1b2c3d4',
  if (!full) 'latest_chapter_number': 39,
  if (full)
    'genres': [
      {'id': 1, 'name': 'Action', 'slug': 'action'},
      {'id': 2, 'name': 'Fantasy', 'slug': 'fantasy'},
    ],
  if (full)
    'latest_chapters': [
      {
        'number': 40,
        'is_premium': false,
        'early_access_until': '2026-12-09T00:00:00Z',
        'published_at': '2026-12-05T18:00:00Z',
      },
      {
        'number': 39.5,
        'is_premium': false,
        'early_access_until': '2026-12-01T00:00:00Z',
        'published_at': '2026-11-28T18:00:00Z',
      },
      {'number': 39, 'is_premium': true, 'published_at': null},
    ],
};

String browsePage(
  List<Map<String, Object?>> items, {
  int current = 1,
  int total = 1,
}) => page([
  island('SearchBar', {'contentMode': 'comics'}),
  island('BrowseFilters', {
    'initialSeries': items,
    'initialCurrentPage': current,
    'initialTotalPages': total,
  }),
]);

class FakeHttp implements SourceHttp {
  final Map<String, String> pages = {};
  final List<Uri> requests = [];
  SourceException? failure;

  @override
  Future<String> getText(String sourceId, Uri url) async {
    requests.add(url);
    if (failure != null) throw failure!;
    final body = pages[url.toString()];
    if (body == null) throw SourceNotFound(sourceId, url.toString());
    return body;
  }
}

class FakeBrowser implements SourceBrowser {
  final Map<String, String> pages = {};
  final List<Uri> requests = [];
  SourceException? failure;

  /// The selectors pages were asked to wait for.
  final List<String> waitedFor = [];

  @override
  Future<String> getPage(String sourceId, Uri url, {String? waitFor}) async {
    requests.add(url);
    if (waitFor != null) waitedFor.add(waitFor);
    if (failure != null) throw failure!;
    final body = pages[url.toString()];
    if (body == null) throw SourceNotFound(sourceId, url.toString());
    return body;
  }
}

/// A chapter page: the reader component with its images and the chapter list.
String readerPage({
  required List<num> numbers,
  Set<num> premium = const {},
  List<Map<String, Object?>>? pages,
  bool locked = false,
}) => page([
  island('ChapterReader', {
    'seriesSlug': 'ashen-crown-a1b2c3d4',
    'seriesName': 'Ashen Crown',
    'pages':
        pages ??
        [
          {'url': 'https://img.test/p1.webp', 'width': 800, 'height': 1200},
        ],
    'chapterList': [
      for (final n in numbers)
        {
          'id': n.hashCode,
          'number': n,
          'slug': 'chapter-$n',
          'is_premium': premium.contains(n),
          'created_at': '0001-01-01T00:00:00Z',
        },
    ],
    'isLocked': locked,
    'isPremium': locked,
  }),
]);

void main() {
  late FakeHttp http;
  late AsuraSource source;

  setUp(() {
    http = FakeHttp();
    source = AsuraSource(http, clock: () => DateTime.utc(2026, 12, 7));
  });

  group('astro props', () {
    test('decodes nested values and groups islands by component', () {
      final islands = readAstroIslands(
        page([
          island('Thing', {
            'n': 3,
            'list': [
              {'a': 'x'},
              {'a': 'y'},
            ],
          }),
          island('Thing', {'n': 4}),
        ]),
      );
      expect(islands['Thing'], hasLength(2));
      expect(islands['Thing']![0]['n'], 3);
      expect((islands['Thing']![0]['list']! as List)[1], {'a': 'y'});
    });

    test('skips islands without readable props', () {
      const broken =
          '<astro-island component-url="/_astro/Bad.x.js" props="{not json"></astro-island>'
          '<astro-island component-url="/_astro/Empty.x.js"></astro-island>';
      expect(readAstroIslands(broken), isEmpty);
    });
  });

  test('latest reads the browse page and reports more pages', () async {
    http.pages['https://asurascans.com/browse?sort=update'] = browsePage(
      [series('ashen-crown', 'Ashen Crown'), series('glasswing', 'Glasswing')],
      current: 1,
      total: 3,
    );

    final result = await source.browse(
      const BrowseRequest(section: CatalogSection.latest),
    );

    expect(result.hasMore, isTrue);
    expect(result.items.map((s) => s.name), ['Ashen Crown', 'Glasswing']);
    final first = result.items.first;
    expect(first.key, 'ashen-crown');
    expect(first.url, 'https://asurascans.com/comics/ashen-crown-a1b2c3d4');
    expect(first.coverUrl, 'https://img.test/ashen-crown.webp');
    expect(first.alternativeNames, contains('다른 이름'));
    expect(first.author, 'Sample Author');
    expect(first.chapterCount, 40);
    expect(first.latestChapterNumber, 40);
  });

  test('later pages and the popular order use the right address', () async {
    http.pages['https://asurascans.com/browse?sort=popular&page=2'] =
        browsePage(
          [series('second-tide', 'Second Tide')],
          current: 2,
          total: 2,
        );

    final result = await source.browse(
      const BrowseRequest(section: CatalogSection.popular, page: 2),
    );

    expect(result.hasMore, isFalse);
    expect(result.items.single.name, 'Second Tide');
  });

  test('search sends the query', () async {
    http.pages['https://asurascans.com/browse?search=tide'] = browsePage([
      series('second-tide', 'Second Tide'),
    ]);
    final result = await source.search(' tide ');
    expect(result.items.single.key, 'second-tide');
  });

  test(
    'trending takes the comics block from the home page, not novels',
    () async {
      http.pages['https://asurascans.com/'] = page([
        island('TrendingSection', {
          'title': 'Trending Comics',
          'allHref': '/browse/comics',
          'items': [series('hollow-summit', 'Hollow Summit', full: false)],
        }),
        island('TrendingSection', {
          'title': 'Trending Novels',
          'allHref': '/novels',
          'items': [series('a-novel', 'A Novel', full: false)],
        }),
      ]);

      final result = await source.browse(
        const BrowseRequest(section: CatalogSection.trending),
      );

      expect(result.items.map((s) => s.name), ['Hollow Summit']);
      expect(result.items.single.latestChapterNumber, 39);
      expect(
        result.items.single.coverUrl,
        'https://img.test/hollow-summit.webp',
      );
    },
  );

  test(
    'details come from memory after a listing, without another request',
    () async {
      http.pages['https://asurascans.com/browse?sort=update'] = browsePage([
        series('ashen-crown', 'Ashen Crown'),
      ]);
      await source.browse(const BrowseRequest(section: CatalogSection.latest));
      final requestsBefore = http.requests.length;

      final d = await source.details('ashen-crown');

      expect(http.requests.length, requestsBefore);
      expect(d.name, 'Ashen Crown');
      expect(d.description, 'First line.Second & last.');
      expect(d.alternativeNames, ['Ashen Crown (Other Name)', '다른 이름']);
      expect(d.author, 'Sample Author');
      expect(d.artist, 'Sample Studio');
      expect(d.genres, ['Action', 'Fantasy']);
    },
  );

  test(
    'preview chapters mark premium and early-access chapters as locked',
    () async {
      http.pages['https://asurascans.com/browse?sort=update'] = browsePage([
        series('ashen-crown', 'Ashen Crown'),
      ]);
      await source.browse(const BrowseRequest(section: CatalogSection.latest));

      final chapters = (await source.details('ashen-crown')).previewChapters;

      expect(chapters.map((c) => c.numberText), [
        'Chapter 40',
        'Chapter 39.5',
        'Chapter 39',
      ]);
      // 40: early access until the 9th, and "now" is the 7th.
      expect(chapters.map((c) => c.locked), [true, false, true]);
    },
  );

  test(
    'details for an unseen series are found by searching its slug words',
    () async {
      http.pages['https://asurascans.com/browse?search=nine+quiet+blades'] =
          browsePage([series('nine-quiet-blades', 'Nine Quiet Blades')]);
      final d = await source.details('nine-quiet-blades');
      expect(d.name, 'Nine Quiet Blades');
    },
  );

  test(
    'a thin trending record is filled in before details are returned',
    () async {
      http.pages['https://asurascans.com/'] = page([
        island('TrendingSection', {
          'title': 'Trending Comics',
          'allHref': '/browse/comics',
          'items': [series('glasswing', 'Glasswing', full: false)],
        }),
      ]);
      http.pages['https://asurascans.com/browse?search=glasswing'] = browsePage(
        [series('glasswing', 'Glasswing')],
      );
      await source.browse(
        const BrowseRequest(section: CatalogSection.trending),
      );

      final d = await source.details('glasswing');
      expect(d.alternativeNames, isNotEmpty);
      expect(d.author, 'Sample Author');
    },
  );

  test('one search is enough when the site sends no other names', () async {
    final record = series('nine-quiet-blades', 'Nine Quiet Blades')
      ..remove('alt_titles');
    http.pages['https://asurascans.com/browse?search=nine+quiet+blades'] =
        browsePage([record]);
    final d = await source.details('nine-quiet-blades');
    expect(d.alternativeNames, isEmpty);
    expect(http.requests, hasLength(1));
  });

  test('an unknown series is reported as not found', () async {
    http.pages['https://asurascans.com/browse?search=no+such'] = browsePage([]);
    expect(() => source.details('no-such'), throwsA(isA<SourceNotFound>()));
  });

  test('a page without series data means the source changed', () async {
    http.pages['https://asurascans.com/browse?sort=update'] = page([
      island('SearchBar', {'contentMode': 'comics'}),
    ]);
    expect(
      () => source.browse(const BrowseRequest(section: CatalogSection.latest)),
      throwsA(isA<SourceChanged>()),
    );
  });

  test('malformed records are skipped, not fatal', () async {
    http.pages['https://asurascans.com/browse?sort=update'] = browsePage([
      {'slug': 'no-title'},
      {'title': 'No slug'},
      series('glasswing', 'Glasswing'),
    ]);
    final result = await source.browse(
      const BrowseRequest(section: CatalogSection.latest),
    );
    expect(result.items.single.key, 'glasswing');
  });

  group('chapters and pages', () {
    late FakeBrowser browser;
    const chapterBase =
        'https://asurascans.com/comics/ashen-crown-a1b2c3d4/chapter';

    setUp(() {
      browser = FakeBrowser();
      source = AsuraSource(
        http,
        browser: browser,
        clock: () => DateTime.utc(2026, 12, 7),
      );
      http.pages['https://asurascans.com/browse?sort=update'] = browsePage([
        series('ashen-crown', 'Ashen Crown'),
      ]);
    });

    Future<void> seeListing() =>
        source.browse(const BrowseRequest(section: CatalogSection.latest));

    test('the chapter list is read from the newest free chapter page', () async {
      // In the listing, 40 is in early access and 39.5 is the newest free one.
      browser.pages['$chapterBase/39.5'] = readerPage(
        numbers: [40, 39.5, 39, 38, 1],
        premium: {39},
      );
      await seeListing();

      final chapters = await source.chapters('ashen-crown');

      expect(browser.requests.single.toString(), '$chapterBase/39.5');
      expect(chapters.map((c) => c.key), ['40', '39.5', '39', '38', '1']);
      expect(chapters.map((c) => c.numberText).first, 'Chapter 40');
      // 40: early access, known from the listing. 39: premium in both.
      expect(chapters.map((c) => c.locked), [true, false, true, false, false]);
      // Dates come from the listing; the list's placeholder dates are dropped.
      expect(chapters[1].uploadedAt, DateTime.utc(2026, 11, 28, 18));
      expect(chapters[3].uploadedAt, isNull);
    });

    test('the chapter list is asked for once', () async {
      browser.pages['$chapterBase/39.5'] = readerPage(numbers: [40, 39.5]);
      await seeListing();
      await source.chapters('ashen-crown');
      await source.chapters('ashen-crown');
      expect(browser.requests, hasLength(1));
    });

    test('a fresh list is read from the site again', () async {
      browser.pages['$chapterBase/39.5'] = readerPage(numbers: [40, 39.5]);
      http.pages['https://asurascans.com/browse?search=ashen+crown'] =
          browsePage([series('ashen-crown', 'Ashen Crown')]);
      await seeListing();
      expect(await source.chapters('ashen-crown'), hasLength(2));

      browser.pages['$chapterBase/39.5'] = readerPage(numbers: [41, 40, 39.5]);
      final fresh = await source.chapters('ashen-crown', fresh: true);
      expect(fresh.first.key, '41');
      // The listing is asked for again too: it says what is still locked.
      expect(http.requests.last.toString(), contains('search=ashen+crown'));
      // And the fresh list is the one kept.
      expect(await source.chapters('ashen-crown'), hasLength(3));
      expect(browser.requests, hasLength(2));
    });

    test(
      'when the newest free chapter is gone, the first chapter is tried',
      () async {
        browser.pages['$chapterBase/1'] = readerPage(numbers: [2, 1]);
        await seeListing();
        final chapters = await source.chapters('ashen-crown');
        expect(chapters, hasLength(2));
        expect(browser.requests.map((u) => u.pathSegments.last), ['39.5', '1']);
      },
    );

    test('a series not seen yet is looked up before its chapters', () async {
      http.pages['https://asurascans.com/browse?search=ashen+crown'] =
          browsePage([series('ashen-crown', 'Ashen Crown')]);
      browser.pages['$chapterBase/39.5'] = readerPage(numbers: [39.5]);
      expect(await source.chapters('ashen-crown'), hasLength(1));
    });

    test('a remembered series opens its pages without a search', () async {
      browser.pages['$chapterBase/38'] = readerPage(
        numbers: [38],
        pages: [
          {'url': 'https://img.test/38/a.webp', 'width': 900, 'height': 1600},
        ],
      );
      source.remember(
        const SeriesDetails(
          key: 'ashen-crown',
          name: 'Ashen Crown',
          url: 'https://asurascans.com/comics/ashen-crown-a1b2c3d4',
        ),
      );
      expect(await source.pages('ashen-crown', '38'), hasLength(1));
      expect(http.requests, isEmpty);
    });

    test('pages come in order with their sizes and the referer', () async {
      browser.pages['$chapterBase/38'] = readerPage(
        numbers: [40, 39.5, 39, 38],
        pages: [
          {'url': 'https://img.test/38/a.webp', 'width': 900, 'height': 16000},
          {'url': 'https://img.test/38/b.webp', 'width': 900, 'height': 3180},
        ],
      );
      await seeListing();

      final pages = await source.pages('ashen-crown', '38');

      expect(pages.map((p) => p.url), [
        'https://img.test/38/a.webp',
        'https://img.test/38/b.webp',
      ]);
      expect(pages.first.width, 900);
      expect(pages.first.height, 16000);
      expect(pages.first.headers, {'Referer': 'https://asurascans.com/'});
      // Reading a chapter also brings the chapter list along.
      expect(await source.chapters('ashen-crown'), hasLength(4));
      expect(browser.requests, hasLength(1));
    });

    test('a chapter known to be locked is refused without a request', () async {
      await seeListing();
      expect(
        () => source.pages('ashen-crown', '40'),
        throwsA(isA<ChapterLocked>()),
      );
      expect(
        () => source.pages('ashen-crown', '39'),
        throwsA(isA<ChapterLocked>()),
      );
      await Future<void>.delayed(Duration.zero);
      expect(browser.requests, isEmpty);
    });

    test('a chapter the page reports as locked is refused', () async {
      browser.pages['$chapterBase/12'] = readerPage(
        numbers: [12],
        pages: [],
        locked: true,
      );
      await seeListing();
      expect(
        () => source.pages('ashen-crown', '12'),
        throwsA(isA<ChapterLocked>()),
      );
    });

    test('a verification request from the browser is passed on', () async {
      browser.failure = const ChallengeRequired('asura', url: 'https://x.test');
      await seeListing();
      expect(
        () => source.chapters('ashen-crown'),
        throwsA(isA<ChallengeRequired>()),
      );
    });

    test(
      'a chapter page without reader data means the source changed',
      () async {
        browser.pages['$chapterBase/39.5'] = page([
          island('SearchBar', {'contentMode': 'comics'}),
        ]);
        await seeListing();
        expect(
          () => source.chapters('ashen-crown'),
          throwsA(isA<SourceChanged>()),
        );
      },
    );

    test(
      'without a browser, verification is asked for with the page address',
      () async {
        source = AsuraSource(http);
        await seeListing();
        await expectLater(
          source.pages('ashen-crown', '38'),
          throwsA(
            isA<ChallengeRequired>().having(
              (e) => e.url,
              'url',
              '$chapterBase/38',
            ),
          ),
        );
      },
    );
  });

  group('failureFor', () {
    final url = Uri.parse('https://example.test/x');
    SourceException? check(
      int status, {
      Map<String, List<String>> headers = const {},
      String body = '',
    }) => failureFor('s', url, status, headers, body);

    test('success is not a failure', () => expect(check(200), isNull));

    test('a verification page is a challenge, with the page to open', () {
      final f = check(
        403,
        headers: {
          'server': ['cloudflare'],
        },
      );
      expect(f, isA<ChallengeRequired>());
      expect((f! as ChallengeRequired).url, url.toString());
      expect(
        check(503, body: '<title>Just a moment...</title>'),
        isA<ChallengeRequired>(),
      );
    });

    test('other statuses map to their meaning', () {
      expect(check(404), isA<SourceNotFound>());
      expect(check(429), isA<RateLimited>());
      expect(check(502), isA<SourceOffline>());
      expect(check(403), isA<SourceChanged>());
    });
  });
}
