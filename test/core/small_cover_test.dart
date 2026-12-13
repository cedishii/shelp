import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/small_cover.dart';

void main() {
  test('sites with small covers are asked for those', () {
    const asura = 'https://cdn.asurascans.com/asura-images/covers/a.773541';
    expect(smallCover('$asura.webp'), '$asura-400.webp');
    expect(smallCover('$asura-400.webp'), '$asura-400.webp');
    expect(
      smallCover('https://storage.vortexscans.org/upload/series/a.png'),
      'https://i0.wp.com/storage.vortexscans.org/upload/series/a.png'
      '?w=400&quality=85&strip=all&ssl=1',
    );
  });

  test('any other cover is left as it is', () {
    const other = 'https://img.test/covers/a.webp';
    expect(smallCover(other), other);
  });
}
