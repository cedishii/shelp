import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/madara/madara_source.dart';

import 'asura_source_test.dart' show FakeBrowser, FakeHttp;

// Pages are written here with invented series, in the template's markup.

const site = MadaraSite(
  id: 'sample',
  name: 'Sample Toons',
  baseUrl: 'https://sample.test',
  listPath: 'webtoons',
  seriesPath: 'serie',
);

String card(String slug, String name, String chapter, String date) =>
    '''
<div class="page-item-detail manga">
  <div class="item-thumb"><a href="https://sample.test/serie/$slug/" title="$name">
    <img src="https://img.test/$slug.jpg" alt="$name"/><span class="manga-title-badges">TOP</span></a></div>
  <div class="item-summary">
    <div class="post-title font-title"><h3 class="h5">
      <a href="https://sample.test/serie/$slug/">$name</a></h3></div>
    <div class="list-chapter"><div class="chapter-item">
      <span class="chapter font-meta"><a href="https://sample.test/serie/$slug/x/"> $chapter </a></span>
      <span class="post-on font-meta"> $date </span></div></div>
  </div>
</div>''';

String listing(List<String> cards, {int? next}) =>
    '<html><body>${cards.join()}'
    '${next == null ? '' : '<a href="https://sample.test/webtoons/page/$next/">next</a>'}'
    '</body></html>';

const seriesPage = '''
<div class="summary_image"><a href="#"><img data-src="https://img.test/ac-big.jpg" src="data:image/gif;base64,AAAA"></a></div>
<div class="post-title"><h1>Ashen Crown <span class="manga-title-badges custom end">END</span></h1></div>
<div class="post-content_item"><div class="summary-heading"><h5>Alt Name(s)</h5></div>
  <div class="summary-content"> Crown of Ash, 재의 왕관; Ashen Crown </div></div>
<div class="post-content_item"><div class="summary-heading"><h5>Writer(s)</h5></div>
  <div class="summary-content"><div class="author-content"><a href="#">Sample Author</a></div></div></div>
<div class="post-content_item"><div class="summary-heading"><h5>Artist(s)</h5></div>
  <div class="summary-content"><div class="artist-content"><a href="#">Sample Studio</a></div></div></div>
<div class="post-content_item"><div class="summary-heading"><h5>Genre(s)</h5></div>
  <div class="summary-content"><div class="genres-content"><a href="#">Action</a>, <a href="#">Fantasy</a></div></div></div>
<div class="post-content_item"><div class="summary-heading"><h5>Status</h5></div>
  <div class="summary-content"> Completed </div></div>
<div class="summary__content show-more"><p>First paragraph.</p><p>Second &amp; last.</p></div>
<div id="manga-chapters-holder"><ul>
  <li class="wp-manga-chapter premium-block"><a href="https://sample.test/serie/ashen-crown/chapter-3/"> Chapter 3 </a>
    <span class="chapter-release-date"><i>2 hours ago</i></span></li>
  <li class="wp-manga-chapter "><a href="https://sample.test/serie/ashen-crown/chapter-2-5/"> Chapter 2.5 - Interlude </a>
    <span class="chapter-release-date"><i>Mar 6, 26</i></span></li>
  <li class="wp-manga-chapter "><a href="https://sample.test/serie/ashen-crown/chapter-1/"> Chapter 1 </a>
    <span class="chapter-release-date"><i>January 12, 2025</i></span></li>
</ul></div>''';

void main() {
  late FakeHttp http;
  late MadaraSource source;

  setUp(() {
    http = FakeHttp();
    source = MadaraSource(site, http);
  });

  test('each section asks for its own order, and pages are numbered', () async {
    http.pages['https://sample.test/webtoons/?m_orderby=trending'] = listing([
      card('ashen-crown', 'Ashen Crown', 'Chapter 259', 'Oct 29, 26'),
      card('glasswing', 'Glasswing', 'Chapter 12.5', '3 hours ago'),
    ], next: 2);
    http.pages['https://sample.test/webtoons/page/2/?m_orderby=views'] =
        listing([card('second-tide', 'Second Tide', 'Chapter 4', 'Oct 1, 26')]);

    final first = await source.browse(
      const BrowseRequest(section: CatalogSection.trending),
    );
    expect(first.hasMore, isTrue);
    expect(first.items.map((s) => s.name), ['Ashen Crown', 'Glasswing']);
    expect(first.items[0].key, 'ashen-crown');
    expect(first.items[0].url, 'https://sample.test/serie/ashen-crown/');
    expect(first.items[0].coverUrl, 'https://img.test/ashen-crown.jpg');
    expect(first.items[0].latestChapterNumber, 259);
    expect(first.items[0].latestChapterAt, DateTime(2026, 10, 29));
    expect(first.items[1].latestChapterNumber, 12.5);
    expect(first.items[1].latestChapterAt, isNull);

    final second = await source.browse(
      const BrowseRequest(section: CatalogSection.popular, page: 2),
    );
    expect(second.items.single.name, 'Second Tide');
    expect(second.hasMore, isFalse);
  });

  test('a first page without titles means the source changed', () async {
    http.pages['https://sample.test/webtoons/?m_orderby=latest'] = '<html/>';
    expect(
      () => source.browse(const BrowseRequest(section: CatalogSection.latest)),
      throwsA(isA<SourceChanged>()),
    );
  });

  test('details read the facts rows, without the heading badge', () async {
    http.pages['https://sample.test/serie/ashen-crown/'] = seriesPage;
    final d = await source.details('ashen-crown');
    expect(d.name, 'Ashen Crown');
    expect(d.alternativeNames, ['Crown of Ash', '재의 왕관']);
    expect(d.author, 'Sample Author');
    expect(d.artist, 'Sample Studio');
    expect(d.genres, ['Action', 'Fantasy']);
    expect(d.status, 'completed');
    expect(d.coverUrl, 'https://img.test/ac-big.jpg');
    expect(d.description, 'First paragraph.\n\nSecond & last.');
  });

  test('chapters come from the series page, with locks and dates', () async {
    http.pages['https://sample.test/serie/ashen-crown/'] = seriesPage;
    final chapters = await source.chapters('ashen-crown');
    expect(chapters.map((c) => c.key), [
      'chapter-3',
      'chapter-2-5',
      'chapter-1',
    ]);
    expect(chapters.map((c) => c.number), [3, 2.5, 1]);
    expect(chapters[1].numberText, 'Chapter 2.5 - Interlude');
    expect(chapters.map((c) => c.locked), [true, false, false]);
    expect(chapters[0].uploadedAt, isNull);
    expect(chapters[1].uploadedAt, DateTime(2026, 3, 6));
    expect(chapters[2].uploadedAt, DateTime(2025, 1, 12));
  });

  test('a series page whose chapters load separately is reported', () async {
    http.pages['https://sample.test/serie/x/'] =
        '<div id="manga-chapters-holder"></div>';
    expect(
      () => source.chapters('x'),
      throwsA(
        isA<SourceChanged>().having(
          (e) => e.detail,
          'detail',
          contains('separately'),
        ),
      ),
    );
  });

  test('pages are the reader images, lazy ones included', () async {
    http.pages['https://sample.test/serie/ashen-crown/chapter-1/'] = '''
<img src="https://img.test/banner.png">
<div class="reading-content">
  <div class="page-break"><img class="wp-manga-chapter-img" src=" https://img.test/c1/00.jpg "></div>
  <div class="page-break"><img class="wp-manga-chapter-img" data-src="https://img.test/c1/01.jpg" src="data:image/gif;base64,AA"></div>
</div>''';
    final pages = await source.pages('ashen-crown', 'chapter-1');
    expect(pages.map((p) => p.url), [
      'https://img.test/c1/00.jpg',
      'https://img.test/c1/01.jpg',
    ]);
    expect(pages.first.headers, {'Referer': 'https://sample.test/'});
  });

  test('search is refused for a site that asks for it not to be used', () {
    final quiet = MadaraSource(toonily, http);
    expect(quiet.info.supportsSearch, isFalse);
    expect(() => quiet.search('crown'), throwsA(isA<SourceChanged>()));
    expect(http.requests, isEmpty);
  });

  test('search reads the results list and may be empty', () async {
    http.pages['https://sample.test/?s=crown&post_type=wp-manga'] = '''
<div class="c-tabs-item__content"><div class="post-title"><h3>
  <a href="https://sample.test/serie/ashen-crown/">Ashen Crown</a></h3></div>
  <img src="https://img.test/ac.jpg"></div>''';
    http.pages['https://sample.test/?s=zzz&post_type=wp-manga'] = '<html/>';
    expect((await source.search('crown')).items.single.key, 'ashen-crown');
    expect((await source.search('zzz')).items, isEmpty);
  });

  group('browser session', () {
    test(
      'after a verification answer, pages are read in the browser',
      () async {
        final browser = FakeBrowser();
        source = MadaraSource(site, http, browser: browser);
        http.failure = const ChallengeRequired('sample', url: 'x');
        browser.pages['https://sample.test/serie/ashen-crown/'] = seriesPage;

        expect((await source.details('ashen-crown')).name, 'Ashen Crown');
        expect(await source.chapters('ashen-crown'), hasLength(3));

        // Plain HTTP was tried once, then left alone; the series page was
        // loaded once for both details and chapters.
        expect(http.requests, hasLength(1));
        expect(browser.requests, hasLength(1));
      },
    );

    test(
      'a site known to refuse plain HTTP goes to the browser at once',
      () async {
        final browser = FakeBrowser();
        source = MadaraSource(
          MadaraSite(
            id: site.id,
            name: site.name,
            baseUrl: site.baseUrl,
            seriesPath: site.seriesPath,
            browserOnly: true,
          ),
          http,
          browser: browser,
        );
        browser.pages['https://sample.test/serie/ashen-crown/'] = seriesPage;
        expect((await source.details('ashen-crown')).name, 'Ashen Crown');
        expect(http.requests, isEmpty);
      },
    );

    test('a series page is read again after a while', () async {
      var now = DateTime(2026, 12, 22, 10);
      final browser = FakeBrowser();
      source = MadaraSource(site, http, browser: browser, clock: () => now);
      http.failure = const ChallengeRequired('sample', url: 'x');
      browser.pages['https://sample.test/serie/ashen-crown/'] = seriesPage;
      await source.details('ashen-crown');
      now = now.add(const Duration(minutes: 5));
      await source.chapters('ashen-crown');
      expect(browser.requests, hasLength(2));
    });

    test('without a browser the verification request is passed on', () async {
      http.failure = const ChallengeRequired('sample', url: 'x');
      expect(
        () => source.details('ashen-crown'),
        throwsA(isA<ChallengeRequired>()),
      );
    });

    test('other failures are not retried in the browser', () async {
      final browser = FakeBrowser();
      source = MadaraSource(site, http, browser: browser);
      http.failure = const SourceOffline('sample');
      await expectLater(
        source.details('ashen-crown'),
        throwsA(isA<SourceOffline>()),
      );
      expect(browser.requests, isEmpty);
    });
  });

  test('dates are read in both printed forms; relative ones are not dates', () {
    expect(parseMadaraDate('Mar 6, 26'), DateTime(2026, 3, 6));
    expect(parseMadaraDate('September 30, 2024'), DateTime(2024, 9, 30));
    expect(parseMadaraDate('2 hours ago'), isNull);
    expect(parseMadaraDate(null), isNull);
  });
}
