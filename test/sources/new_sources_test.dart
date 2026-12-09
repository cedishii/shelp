import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/common/embedded_data.dart';
import 'package:shelp/sources/manhuatop/manhuatop_source.dart';
import 'package:shelp/sources/vortex/vortex_source.dart';

import 'asura_source_test.dart' show FakeHttp;

// The pages below are written here with invented series, in the shape of
// each site's markup and embedded data as observed on 2026-12-09.

/// A Next.js page that streams [chunks] of data.
String flightPage(List<String> chunks) =>
    '<html><body>${[for (final c in chunks) '<script>self.__next_f.push([1,${jsonEncode(c)}])</script>'].join()}</body></html>';

void main() {
  late FakeHttp http;
  setUp(() => http = FakeHttp());

  group('embedded data', () {
    test('joins flight chunks and decodes a value split across them', () {
      final page = flightPage(['x:{"a":[1,', '2],"b":"q\\"r"}']);
      final data = nextFlightData(page);
      expect(jsonValueAt(data, data.indexOf('{')), {
        'a': [1, 2],
        'b': 'q"r',
      });
    });

    test('reads fields from JavaScript object literals', () {
      const text = r'{id:5,title:"A \"b\"",n:12.5,on:!0,off:!1}';
      expect(jsStringField(text, 'title'), 'A "b"');
      expect(jsNumberField(text, 'n'), 12.5);
      expect(jsBoolField(text, 'on'), isTrue);
      expect(jsBoolField(text, 'off'), isFalse);
      expect(jsStringField(text, 'missing'), isNull);
    });

    test('a field name inside another does not match', () {
      expect(jsStringField('{subtitle:"x",title:"y"}', 'title'), 'y');
    });
  });

  group('Vortex Scans', () {
    late VortexSource source;
    setUp(() => source = VortexSource(http));

    String post(String slug, String title, {String type = 'MANHWA'}) =>
        r'$R[9]={id:7,slug:"'
        '$slug'
        r'",postTitle:"'
        '$title'
        r'",featuredImage:"https://img.test/'
        '$slug'
        r'.webp",seriesType:"'
        '$type'
        r'",seriesStatus:"ONGOING",chapters:$R[10]=[$R[11]={id:3,number:12,'
        r'title:"",slug:"chapter-12",isLocked:!1}]}';

    test('lists series, skips novels and reports more pages', () async {
      http.pages['https://vortexscans.org/series?sortBy=popular'] =
          '<a href="/series?sortBy=popular&page=2">2</a><script>'
          'initialPosts:\$R[8]=[${post('ashen-crown', 'Ashen Crown')},'
          '${post('glass-novel', 'Glass', type: 'NOVEL')}]</script>';

      final page = await source.browse(
        const BrowseRequest(section: CatalogSection.popular),
      );

      expect(page.items.map((s) => s.name), ['Ashen Crown']);
      expect(page.items.single.coverUrl, 'https://img.test/ashen-crown.webp');
      expect(page.items.single.latestChapterNumber, 12);
      expect(page.hasMore, isTrue);
    });

    test('reads the chapter list with lock flags', () async {
      http.pages['https://vortexscans.org/series/ashen-crown'] =
          r'post:$R[1]={id:7,slug:"ashen-crown",postTitle:"Ashen Crown"},'
          r'initialChapters:$R[2]=[$R[3]={id:2,slug:"chapter-2",number:2,'
          r'title:"",createdAt:"2026-12-08T14:48:34.945Z",isLocked:!0},'
          r'$R[4]={id:1,slug:"chapter-1",number:1,title:"Start",'
          r'createdAt:"2026-12-01T10:00:00.000Z",isLocked:!1}],'
          r'other:$R[5]={id:9,slug:"chapter-99",number:99,title:""}';

      final chapters = await source.chapters('ashen-crown');

      expect(chapters.map((c) => c.key), ['chapter-2', 'chapter-1']);
      expect(chapters.map((c) => c.locked), [true, false]);
      expect(chapters.last.name, 'Start');
      expect(chapters.last.uploadedAt, DateTime.utc(2026, 12, 1, 10));
    });

    test('reads pages in order with their sizes', () async {
      http.pages['https://vortexscans.org/series/ashen-crown/chapter-1'] =
          r'$R[1]={id:2,url:"https://img.test/2.webp",order:2,width:800,height:1280},'
          r'$R[2]={id:1,url:"https://img.test/1.webp",order:1,width:800,height:900}';

      final pages = await source.pages('ashen-crown', 'chapter-1');

      expect(pages.map((p) => p.url), [
        'https://img.test/1.webp',
        'https://img.test/2.webp',
      ]);
      expect(pages.first.height, 900);
    });

    test('a chapter without pages that is locked reports locked', () async {
      http.pages['https://vortexscans.org/series/ashen-crown/chapter-2'] =
          r'$R[1]={id:2,slug:"chapter-2",number:2,title:"",isLocked:!0}';

      expect(
        source.pages('ashen-crown', 'chapter-2'),
        throwsA(isA<ChapterLocked>()),
      );
    });
  });

  group('ManhuaTop', () {
    late ManhuaTopSource source;
    setUp(() => source = ManhuaTopSource(http));

    String card(String slug, String name, {bool placeholder = false}) =>
        '''
<li class="manga-card manga-card-main${placeholder ? ' route-loading-card' : ''}" data-manga-type="Manhua">
  <a class="cover-link" aria-label="$name" href="/manhua/$slug/">
    <img src="https://img.test/$slug.webp"></a>
  <p class="chapter-line"><a href="/manhua/$slug/chapter-14/">Chapter 14</a></p>
</li>''';

    test('lists series without the loading placeholders', () async {
      http.pages['https://manhuatop.org/series/?sort=views'] =
          '<html><header></header><ul>'
          '${card('ashen-crown', 'Ashen Crown')}'
          '${card('ashen-crown', 'Ashen Crown', placeholder: true)}'
          '${card('glasswing', 'Glasswing', placeholder: true)}'
          '</ul><a href="/series/page/2/?sort=views">2</a></html>';

      final page = await source.browse(
        const BrowseRequest(section: CatalogSection.popular),
      );

      expect(page.items.map((s) => s.key), ['ashen-crown']);
      expect(page.items.single.latestChapterNumber, 14);
      expect(page.items.single.type, 'manhua');
      expect(page.hasMore, isTrue);
    });

    String row(int n) =>
        '<article class="chapter-item"><a href="/manhua/ashen-crown/chapter-$n/">'
        '<strong>Chapter $n</strong><time dateTime="2026-08-28T08:20:4${n % 10}Z">'
        'ago</time></a></article>';

    test('follows the chapter tab across its pages', () async {
      http.pages['https://manhuatop.org/manhua/ashen-crown/?tab=chapters'] =
          '<h1 id="manga-title">Ashen Crown</h1>${row(3)}${row(2)}'
          '<a href="/manhua/ashen-crown/?tab=chapters&amp;chapter_page=2">2</a>';
      http.pages['https://manhuatop.org/manhua/ashen-crown/?tab=chapters&chapter_page=2'] =
          '<h1 id="manga-title">Ashen Crown</h1>${row(1)}';

      final chapters = await source.chapters('ashen-crown');

      expect(chapters.map((c) => c.number), [3, 2, 1]);
      expect(chapters.first.key, 'chapter-3');
      expect(chapters.first.uploadedAt, DateTime.utc(2026, 8, 28, 8, 20, 43));
    });

    test('reads reader images and sends no Referer', () async {
      http.pages['https://manhuatop.org/manhua/ashen-crown/chapter-1/'] =
          '<figure class="reader-image"><img src="https://s3.test/1.jpg"></figure>'
          '<figure class="reader-image"><img src="https://s3.test/2.jpg"></figure>';

      final pages = await source.pages('ashen-crown', 'chapter-1');

      expect(pages.map((p) => p.url), [
        'https://s3.test/1.jpg',
        'https://s3.test/2.jpg',
      ]);
      expect(pages.first.headers, isEmpty);
    });

    test('searches by path', () async {
      http.pages['https://manhuatop.org/search/ashen/'] =
          '<header></header>${card('ashen-crown', 'Ashen Crown')}';

      final page = await source.search('ashen');

      expect(page.items.single.name, 'Ashen Crown');
      expect(page.hasMore, isFalse);
    });
  });
}
