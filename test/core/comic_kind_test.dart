import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/comic_kind.dart';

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
}
