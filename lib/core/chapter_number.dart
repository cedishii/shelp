/// Reads the chapter number out of a chapter label such as "Chapter 12.5",
/// "Ch. 7 - The Gate" or "Episode 103".
///
/// Returns null when no number can be read with confidence; callers must then
/// treat the chapter as unmatched rather than guess.
double? parseChapterNumber(String label) {
  final s = label.toLowerCase();

  final marked = RegExp(
    r'(?:chapter|chap|ch|episode|ep)\s*\.?\s*#?\s*(\d+(?:[.\-]\d+)?)',
  ).firstMatch(s);
  if (marked != null) return _toNumber(marked.group(1)!);

  // A bare number is only trusted when it is the whole label, or leads it.
  final bare = RegExp(r'^\s*#?(\d+(?:\.\d+)?)\s*(?:$|[:\-–])').firstMatch(s);
  if (bare != null) return _toNumber(bare.group(1)!);

  return null;
}

double? _toNumber(String text) => double.tryParse(text.replaceAll('-', '.'));

/// Formats a chapter number for display: 12 -> "12", 12.5 -> "12.5".
String formatChapterNumber(double number) {
  return number == number.roundToDouble()
      ? number.toInt().toString()
      : number.toString();
}
