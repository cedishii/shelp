/// The small version of a cover, where a site publishes one for its own
/// pages. Covers are drawn about 116 wide, and the full ones run to several
/// megabytes each. Any other address is returned as it is.
String smallCover(String url) {
  final asura = _asura.firstMatch(url);
  if (asura != null) return '${asura[1]}-400.webp';
  if (url.startsWith(_vortex) && !url.contains('?')) {
    return 'https://i0.wp.com/${url.substring('https://'.length)}'
        '?w=400&quality=85&strip=all&ssl=1';
  }
  return url;
}

final _asura = RegExp(
  r'^(https://cdn\.asurascans\.com/asura-images/covers/.+(?<!-\d{3,4}))\.webp$',
);
const _vortex = 'https://storage.vortexscans.org/';
