import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/mgeko/mgeko_source.dart';

import 'asura_source_test.dart' show FakeHttp;

// The pages below are written here with invented series, in the shape of the
// site's markup.

String updateItem(String slug, String name, String chapter) =>
    '''
<li class="novel-item"><a href="/manga/$slug/" title="$name" class="list-body">
  <figure class="novel-cover"><img class="lazy"
    src="https://img.test/default-placeholder.png"
    data-src="https://img.test/covers/$slug.webp" alt="$name" /></figure>
  <h4 class="novel-title text1row"> $name </h4>
  <h5 class="chapter-title text1row"> Chapter $chapter </h5>
</a></li>''';

String updatesPage(
  List<String> items, {
  int? next,
  List<String> strip = const [],
}) =>
    '''
<html><body>
<div class="swiper-wrapper">${strip.join()}</div>
${next == null ? '' : '<a href="/jumbo/manga/?results=$next&filter=All">next</a>'}
<ul class="novel-list grid col col2 chapters">${items.join()}</ul>
</body></html>''';

String stripItem(String slug, String name) =>
    '''
<div class="swiper-slide novel-item"><a title="$name" href="/manga/$slug/">
  <figure class="novel-cover"><img class="lazy" src="x-placeholder.png"
    data-src="https://img.test/covers/$slug.webp"></figure></a></div>''';

void main() {
  late FakeHttp http;
  late MgekoSource source;

  setUp(() {
    http = FakeHttp();
    source = MgekoSource(http);
  });

  test('latest reads the updates list and reports more pages', () async {
    http.pages['https://www.mgeko.cc/jumbo/manga/'] = updatesPage(
      [
        updateItem('ashen-crown', 'Ashen Crown', '85-eng-li'),
        updateItem('x1y2-glasswing', 'Glasswing', '12-5-eng-li'),
      ],
      next: 2,
      strip: [stripItem('hollow-summit', 'Hollow Summit')],
    );

    final result = await source.browse(
      const BrowseRequest(section: CatalogSection.latest),
    );

    expect(result.hasMore, isTrue);
    // The most-viewed strip is not part of the list.
    expect(result.items.map((s) => s.name), ['Ashen Crown', 'Glasswing']);
    final first = result.items.first;
    expect(first.key, 'ashen-crown');
    expect(first.url, 'https://www.mgeko.cc/manga/ashen-crown/');
    expect(first.coverUrl, 'https://img.test/covers/ashen-crown.webp');
    expect(first.latestChapterNumber, 85);
    expect(result.items[1].latestChapterNumber, 12.5);
  });

  test('later pages and the popular list use the right address', () async {
    http.pages['https://www.mgeko.cc/jumbo/manga/?hot=true&results=3'] =
        updatesPage([updateItem('second-tide', 'Second Tide', '3-eng-li')]);
    final result = await source.browse(
      const BrowseRequest(section: CatalogSection.popular, page: 3),
    );
    expect(result.items.single.name, 'Second Tide');
    expect(result.hasMore, isFalse);
  });

  test('trending is the most-viewed strip', () async {
    http.pages['https://www.mgeko.cc/jumbo/manga/'] = updatesPage(
      [updateItem('ashen-crown', 'Ashen Crown', '85-eng-li')],
      strip: [stripItem('hollow-summit', 'Hollow Summit')],
    );
    final result = await source.browse(
      const BrowseRequest(section: CatalogSection.trending),
    );
    expect(result.items.single.name, 'Hollow Summit');
    expect(
      result.items.single.coverUrl,
      'https://img.test/covers/hollow-summit.webp',
    );
  });

  test('a page without the list means the source changed', () async {
    http.pages['https://www.mgeko.cc/jumbo/manga/'] = '<html></html>';
    expect(
      () => source.browse(const BrowseRequest(section: CatalogSection.latest)),
      throwsA(isA<SourceChanged>()),
    );
  });

  test('search reads results, authors and site-relative covers', () async {
    http.pages['https://www.mgeko.cc/search/?search=crown'] = '''
<ul><li class="novel-item"><a href="/manga/ashen-crown/" title="Ashen Crown">
  <img class="lazy" src="/static/img/loading.gif" data-src='/media/covers/ac.jpg' />
  <h4 class="novel-title text2row"> Ashen Crown </h4>
  <h6 class="text1row">Author(S): Sample Author</h6>
  <div class="novel-stats"><strong> Chapters 40-eng-li</strong></div></a></li>
<li class="novel-item"><a href="/manga/glasswing/" title="Glasswing">
  <img class="lazy" src="/static/img/loading.gif" />
  <h6 class="text1row">Author(S): Updating</h6></a></li></ul>''';

    final result = await source.search(' crown ');

    expect(result.items, hasLength(2));
    expect(result.items[0].author, 'Sample Author');
    expect(
      result.items[0].coverUrl,
      'https://www.mgeko.cc/media/covers/ac.jpg',
    );
    expect(result.items[0].latestChapterNumber, 40);
    // "Updating" is the site's word for unknown; a spinner is not a cover.
    expect(result.items[1].author, isNull);
    expect(result.items[1].coverUrl, isNull);
  });

  test('a search with no results is empty, not an error', () async {
    http.pages['https://www.mgeko.cc/search/?search=zzz'] = '<html></html>';
    expect((await source.search('zzz')).items, isEmpty);
  });

  test(
    'details read names, people, kind, status, genres and summary',
    () async {
      http.pages['https://www.mgeko.cc/manga/ashen-crown/'] = '''
<figure class="cover"><img class="lazy" src="p-placeholder.png"
  data-src="https://img.test/covers/ac.jpg" /></figure>
<h1 itemprop="name" class="novel-title text2row"> Ashen Crown </h1>
<h2 class="alternative-title text1row"> Crown of Ash; Ashen Crown, the First; Updating; 재의 왕관 </h2>
<span itemprop="author">Sample Author</span>
<div class="header-stats"><span><strong class="ongoing">Ongoing</strong></span></div>
<div class="categories"><ul>
  <li><a class="property-item"> Action </a></li>
  <li><a class="property-item"> Fantasy </a></li>
  <li><a class="property-item"> manhwa </a></li></ul></div>
<p class="description"> Ashen Crown is a comic in english. The Summary is <br><br>
  First line.<br>Second &amp; last. </p>''';

      final d = await source.details('ashen-crown');

      expect(d.name, 'Ashen Crown');
      expect(d.alternativeNames, [
        'Crown of Ash',
        'Ashen Crown, the First',
        '재의 왕관',
      ]);
      expect(d.author, 'Sample Author');
      expect(d.type, 'manhwa');
      expect(d.status, 'ongoing');
      expect(d.genres, ['Action', 'Fantasy']);
      expect(d.coverUrl, 'https://img.test/covers/ac.jpg');
      expect(d.description, 'First line.\nSecond & last.');
    },
  );

  test('chapters keep their order, keys, numbers and dates', () async {
    http.pages['https://www.mgeko.cc/manga/ashen-crown/all-chapters/'] = '''
<ul class="chapter-list">
<li><a href="/reader/en/ashen-crown-chapter-12-5-eng-li/">
  <strong class="chapter-title"> 12-5-eng-li </strong>
  <time class="chapter-update" datetime="Dec. 6, 2026, 7:55 a.m.">2 days</time></a></li>
<li><a href="/reader/en/ashen-crown-chapter-12-s1-end-eng-li/">
  <strong class="chapter-title"> 12-s1-end-eng-li </strong>
  <time class="chapter-update" datetime="March 3, 2026, noon">9 months</time></a></li>
<li><a href="/reader/en/ashen-crown-chapter-extra-eng-li/">
  <strong class="chapter-title"> extra-eng-li </strong></a></li>
</ul>''';

    final chapters = await source.chapters('ashen-crown');

    expect(chapters.map((c) => c.key), [
      'ashen-crown-chapter-12-5-eng-li',
      'ashen-crown-chapter-12-s1-end-eng-li',
      'ashen-crown-chapter-extra-eng-li',
    ]);
    expect(chapters.map((c) => c.number), [12.5, 12, null]);
    expect(chapters.map((c) => c.numberText), [
      'Chapter 12.5',
      'Chapter 12',
      'extra-eng-li',
    ]);
    expect(chapters[0].uploadedAt, DateTime(2026, 12, 6, 7, 55));
    expect(chapters[1].uploadedAt, DateTime(2026, 3, 3, 12));
    expect(chapters[2].uploadedAt, isNull);
    expect(chapters.every((c) => !c.locked), isTrue);
  });

  test('pages come from the reader in order, with the referer', () async {
    http.pages['https://www.mgeko.cc/reader/en/ashen-crown-chapter-1-eng-li/'] =
        '''
<img src="https://img.test/banner.png">
<div id="chapter-reader">
  <img class="mgr-page" src="https://img.test/c1/0.jpg"><br>
  <img class="mgr-page" src="https://img.test/c1/1.jpg"></div>''';

    final pages = await source.pages(
      'ashen-crown',
      'ashen-crown-chapter-1-eng-li',
    );

    expect(pages.map((p) => p.url), [
      'https://img.test/c1/0.jpg',
      'https://img.test/c1/1.jpg',
    ]);
    expect(pages.first.headers, {'Referer': 'https://www.mgeko.cc/'});
  });

  test('a reader page without images means the source changed', () async {
    http.pages['https://www.mgeko.cc/reader/en/x/'] = '<html></html>';
    expect(() => source.pages('a', 'x'), throwsA(isA<SourceChanged>()));
  });

  test('chapter labels are read as numbers only when they hold one', () {
    expect(mgekoChapterNumber('85-eng-li'), 85);
    expect(mgekoChapterNumber('191-2-eng-li'), 191.2);
    expect(mgekoChapterNumber('Chapter 7-eng-li'), 7);
    expect(mgekoChapterNumber('Chapters 1-eng-li'), 1);
    expect(mgekoChapterNumber('73-s2-start-eng-li'), 73);
    expect(mgekoChapterNumber('72-5-season-1-epilogue-eng-li'), 72.5);
    expect(mgekoChapterNumber('69.asura-eng-li'), 69);
    expect(mgekoChapterNumber('extra-eng-li'), isNull);
  });

  test('dates in the site format are read; anything else is not a date', () {
    expect(
      parseMgekoDate('Sept. 30, 2026, 11 p.m.'),
      DateTime(2026, 9, 30, 23),
    );
    expect(parseMgekoDate('June 1, 2026, midnight'), DateTime(2026, 6, 1));
    expect(
      parseMgekoDate('Jan. 2, 2026, 12:05 a.m.'),
      DateTime(2026, 1, 2, 0, 5),
    );
    expect(parseMgekoDate('2 days, 17 hours'), isNull);
    expect(parseMgekoDate(null), isNull);
  });
}
