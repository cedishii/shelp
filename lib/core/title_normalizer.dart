/// Turns a series name into a comparison form, so the same series listed with
/// different punctuation, casing or edition tags compares equal.
///
/// This is only the first step of title matching (see docs/SOURCES.md): it
/// makes spelling variants equal. Different names for the same series are
/// handled through aliases, not here.
///
/// Discover checks every listed name against the library each time a list
/// changes, so answers are remembered.
String normalizeTitle(String raw) {
  final known = _memo[raw];
  if (known != null) return known;
  final result = _normalize(raw);
  if (_memo.length >= _memoSize) _memo.remove(_memo.keys.first);
  _memo[raw] = result;
  return result;
}

const _memoSize = 5000;
final Map<String, String> _memo = {};

final _tags = RegExp(r'[\(\[\{][^\)\]\}]*[\)\]\}]');
final _apostrophes = RegExp(r"['’`]");
final _seasonN = RegExp(r'\bseason\s*(\d+)\b');
final _nthSeason = RegExp(r'\b(\d+)(?:st|nd|rd|th)\s+season\b');
final _notLetters = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _spaces = RegExp(r'\s+');

String _normalize(String raw) {
  var s = raw.toLowerCase().trim();

  // Edition and release tags carry no identity: "(Remake)", "[Official]".
  s = s.replaceAll(_tags, ' ');

  s = _stripDiacritics(s);
  s = s.replaceAll('&', ' and ');
  s = s.replaceAll(_apostrophes, '');

  // "Season 2", "2nd Season", "S2" -> "s2".
  s = s.replaceAllMapped(_seasonN, (m) => 's${m.group(1)}');
  s = s.replaceAllMapped(_nthSeason, (m) => 's${m.group(1)}');

  // Everything that is not a letter or digit becomes a space.
  s = s.replaceAll(_notLetters, ' ').trim();

  final words = s.split(_spaces).where((w) => w.isNotEmpty).toList();
  if (words.length > 1 && const {'the', 'a', 'an'}.contains(words.first)) {
    words.removeAt(0);
  }
  return words.map((w) => _numberWords[w] ?? w).join(' ');
}

const _numberWords = {
  'zero': '0',
  'one': '1',
  'two': '2',
  'three': '3',
  'four': '4',
  'five': '5',
  'six': '6',
  'seven': '7',
  'eight': '8',
  'nine': '9',
  'ten': '10',
};

const _diacritics = {
  'a': 'àáâãäåā',
  'c': 'çćč',
  'e': 'èéêëēė',
  'i': 'ìíîïī',
  'n': 'ñń',
  'o': 'òóôõöøō',
  's': 'śš',
  'u': 'ùúûüū',
  'y': 'ýÿ',
  'z': 'žźż',
};

/// Each accented letter by its code, to its plain letter.
final Map<int, String> _plainOf = {
  for (final entry in _diacritics.entries)
    for (final rune in entry.value.runes) rune: entry.key,
};

String _stripDiacritics(String s) {
  // Most names are plain ASCII: nothing to do.
  if (!s.codeUnits.any((c) => c > 127)) return s;
  final out = StringBuffer();
  for (final rune in s.runes) {
    final plain = _plainOf[rune];
    if (plain != null) {
      out.write(plain);
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}
