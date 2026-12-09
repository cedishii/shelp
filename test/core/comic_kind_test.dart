import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/comic_kind.dart';
import 'package:shelp/data/net/source_browser.dart';
import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/sources/api/built_in.dart';

class _NoHttp implements SourceHttp {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoBrowser implements SourceBrowser {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('only a type that says manga goes on the manga shelf', () {
    expect(kindOf('manga'), ComicKind.manga);
    expect(kindOf('MANGA'), ComicKind.manga);
    expect(kindOf('Manga '), ComicKind.manga);
    expect(kindOf('manhwa'), ComicKind.webtoon);
    expect(kindOf('Manhua'), ComicKind.webtoon);
    expect(kindOf('webtoon'), ComicKind.webtoon);
    expect(kindOf('Manhwa, Manga'), ComicKind.webtoon);
  });

  test('an unknown or missing type goes with manhwa and manhua', () {
    expect(kindOf(null), ComicKind.webtoon);
    expect(kindOf(''), ComicKind.webtoon);
    expect(kindOf('comic'), ComicKind.webtoon);
  });

  test('a manga label counts only from a source that publishes manga', () {
    // A scanlation site that labels a Korean series "MANGA".
    expect(
      shelfOf(sourcePublishesManga: false, type: 'MANGA'),
      ComicKind.webtoon,
    );
    expect(shelfOf(sourcePublishesManga: true, type: 'manga'), ComicKind.manga);
    expect(
      shelfOf(sourcePublishesManga: true, type: 'manhwa'),
      ComicKind.webtoon,
    );
  });

  test('no built-in source is marked as publishing manga yet', () {
    // Kept honest on purpose: none of them carries Japanese manga.
    expect(
      builtInSources(
        _NoHttp(),
        _NoBrowser(),
      ).where((s) => s.info.publishesManga),
      isEmpty,
    );
  });
}
