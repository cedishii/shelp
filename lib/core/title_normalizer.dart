/// Turns a series name into a comparison form, so the same series listed with
/// different punctuation, casing or edition tags compares equal.
///
/// This is only the first step of title matching (see docs/SOURCES.md): it
/// makes spelling variants equal. Different names for the same series are
/// handled through aliases, not here.
String normalizeTitle(String raw) {
  var s = raw.toLowerCase().trim();

  // Edition and release tags carry no identity: "(Remake)", "[Official]".
  s = s.replaceAll(RegExp(r'[\(\[\{][^\)\]\}]*[\)\]\}]'), ' ');

  s = _stripDiacritics(s);
  s = s.replaceAll('&', ' and ');
  s = s.replaceAll(RegExp(r"['’`]"), '');

  // "Season 2", "2nd Season", "S2" -> "s2".
  s = s.replaceAllMapped(
    RegExp(r'\bseason\s*(\d+)\b'),
    (m) => 's${m.group(1)}',
  );
  s = s.replaceAllMapped(
    RegExp(r'\b(\d+)(?:st|nd|rd|th)\s+season\b'),
    (m) => 's${m.group(1)}',
  );

  // Everything that is not a letter or digit becomes a space.
  s = s.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();

  final words = s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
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

String _stripDiacritics(String s) {
  final out = StringBuffer();
  for (final rune in s.runes) {
    final ch = String.fromCharCode(rune);
    String? plain;
    for (final entry in _diacritics.entries) {
      if (entry.value.contains(ch)) {
        plain = entry.key;
        break;
      }
    }
    out.write(plain ?? ch);
  }
  return out.toString();
}
