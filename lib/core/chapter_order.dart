import '../sources/api/models.dart';

/// The chapters around one chapter, in reading order.
typedef ChapterNeighbours = ({ChapterInfo? previous, ChapterInfo? next});

/// Puts a source's chapter list in reading order, first chapter first.
///
/// When every chapter has a number the numbers decide. Otherwise the source's
/// own order is trusted, and sources list the newest chapter first.
List<ChapterInfo> inReadingOrder(List<ChapterInfo> chapters) {
  if (chapters.every((c) => c.number != null)) {
    final indexed = chapters.indexed.toList()
      ..sort((a, b) {
        final byNumber = a.$2.number!.compareTo(b.$2.number!);
        // Equal numbers keep the source's order, reversed like the rest.
        return byNumber != 0 ? byNumber : b.$1.compareTo(a.$1);
      });
    return [for (final e in indexed) e.$2];
  }
  return chapters.reversed.toList();
}

/// The newest chapter that can be opened; null when there is none.
ChapterInfo? newestOpenOf(List<ChapterInfo> chapters) =>
    inReadingOrder(chapters).where((c) => !c.locked).lastOrNull;

/// The chapter before and after [chapterKey]; null at either end, or when the
/// chapter is not in the list.
ChapterNeighbours neighboursOf(List<ChapterInfo> chapters, String chapterKey) {
  final ordered = inReadingOrder(chapters);
  final at = ordered.indexWhere((c) => c.key == chapterKey);
  if (at < 0) return (previous: null, next: null);
  return (
    previous: at > 0 ? ordered[at - 1] : null,
    next: at + 1 < ordered.length ? ordered[at + 1] : null,
  );
}
