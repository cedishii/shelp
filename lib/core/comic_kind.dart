/// The two shelves the app keeps apart: long vertical strips (manhwa, manhua,
/// webtoons) and Japanese manga, which is drawn in small panels on pages.
enum ComicKind { webtoon, manga }

/// Which shelf a title belongs on, from the type its source states.
///
/// Only a type that says manga puts a title on the manga shelf. A missing or
/// unknown type goes with manhwa and manhua, because most sources in the app
/// publish those.
ComicKind kindOf(String? type) {
  final t = type?.toLowerCase().trim();
  if (t == null || t.isEmpty) return ComicKind.webtoon;
  if (t.contains('manhwa') || t.contains('manhua') || t.contains('webtoon')) {
    return ComicKind.webtoon;
  }
  return t.contains('manga') ? ComicKind.manga : ComicKind.webtoon;
}

/// Which shelf a title from a source belongs on. A source that does not
/// publish manga puts everything with manhwa and manhua, whatever its type
/// label says.
ComicKind shelfOf({required bool sourcePublishesManga, String? type}) =>
    sourcePublishesManga ? kindOf(type) : ComicKind.webtoon;

extension ComicKindLabel on ComicKind {
  String get label => switch (this) {
    ComicKind.webtoon => 'Manhwa & Manhua',
    ComicKind.manga => 'Manga',
  };
}
