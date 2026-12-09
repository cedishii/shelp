import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/mistscans/mistscans_source.dart';

import 'asura_source_test.dart' show FakeBrowser;

// Pages written here with invented series, in the shape of the pages the user
// saved from mistscans.org on 2026-12-09.

String _reader(String json) =>
    '<script id="chapter-offline-data" type="application/json">$json</script>';

void main() {
  late FakeBrowser browser;
  late MistScansSource source;

  setUp(() {
    browser = FakeBrowser();
    source = MistScansSource(browser);
  });

  test('lists recently updated series with their newest chapter', () async {
    browser.pages['https://mistscans.org/recently-updated'] = '''
<article class="ru-card"><div class="ru-media"><a class="ru-cover" href="/ashen-crown">
  <img src="data:image/gif;base64,R0lG" data-src="https://img.test/ashen.avif"></a></div>
  <div class="ru-body"><h2 class="ru-title"><a href="/ashen-crown">Ashen Crown</a></h2>
  <div class="ru-list"><a class="ru-row ru-row--paid" href="/ashen-crown-chapter-31"
    data-ch-locked="1" data-ch-label="Chapter 31"><span class="ru-ch">Chapter 31</span></a></div></div>
</article><a href="/recently-updated?page=2">2</a>''';

    final page = await source.browse(
      const BrowseRequest(section: CatalogSection.latest),
    );

    expect(page.items.single.key, 'ashen-crown');
    expect(page.items.single.coverUrl, 'https://img.test/ashen.avif');
    expect(page.items.single.latestChapterNumber, 31);
    expect(page.hasMore, isTrue);
  });

  test('reads details from the structured data and the facts', () async {
    browser.pages['https://mistscans.org/ashen-crown'] = '''
<script type="application/ld+json">{"@graph":[{"@type":"Book","name":"Ashen Crown",
 "description":"A crown.\\nOf ash.","genre":["Action"],"author":{"name":"Kim"},
 "image":"https://img.test/ashen.avif"}]}</script>
<div><div class="text-xs">Status</div><div><span></span> Ongoing </div></div>
<div><div class="text-xs">Type</div><div><span></span> Manhwa </div></div>''';

    final d = await source.details('ashen-crown');

    expect(d.name, 'Ashen Crown');
    expect(d.description, 'A crown.\nOf ash.');
    expect(d.author, 'Kim');
    expect(d.status, 'ongoing');
    expect(d.type, 'manhwa');
    expect(d.genres, ['Action']);
  });

  test('waits for the chapter list and reads locks', () async {
    browser.pages['https://mistscans.org/ashen-crown'] = '''
<div id="chapters-list">
  <a class="chapter-row ru-row--paid" href="/ashen-crown-chapter-2" data-ch-locked="1"
     data-ch-label="Chapter 2"><time datetime="2026-11-30T17:39:34+00:00">x</time></a>
  <a class="chapter-row" href="/ashen-crown-chapter-1"><span class="ru-ch">Chapter 1</span></a>
  <a href="/other-series-chapter-9">not this series</a>
</div>''';

    final chapters = await source.chapters('ashen-crown');

    expect(chapters.map((c) => c.key), [
      'ashen-crown-chapter-2',
      'ashen-crown-chapter-1',
    ]);
    expect(chapters.map((c) => c.locked), [true, false]);
    expect(chapters.map((c) => c.number), [2, 1]);
    expect(chapters.first.uploadedAt, DateTime.utc(2026, 11, 30, 17, 39, 34));
    expect(browser.waitedFor.single, contains('#chapters-list'));
  });

  test('a chapter list that never appears is reported', () async {
    browser.pages['https://mistscans.org/ashen-crown'] =
        '<div id="chapters-list"><div class="animate-pulse"></div></div>';

    expect(source.chapters('ashen-crown'), throwsA(isA<SourceChanged>()));
  });

  test('reads pages from the reader data', () async {
    browser.pages['https://mistscans.org/ashen-crown-chapter-1'] = _reader(
      '{"pages":["https://img.test/1.avif","https://img.test/2.avif"],'
      '"locked":false,"coins":0}',
    );

    final pages = await source.pages('ashen-crown', 'ashen-crown-chapter-1');

    expect(pages.map((p) => p.url), [
      'https://img.test/1.avif',
      'https://img.test/2.avif',
    ]);
  });

  test('a locked chapter reports locked', () async {
    browser.pages['https://mistscans.org/ashen-crown-chapter-2'] = _reader(
      '{"pages":[],"locked":true,"coins":100}',
    );

    expect(
      source.pages('ashen-crown', 'ashen-crown-chapter-2'),
      throwsA(isA<ChapterLocked>()),
    );
  });
}
