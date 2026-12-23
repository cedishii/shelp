import 'dart:convert';

import '../../core/trace.dart';

/// Helpers for data a site embeds in its own pages for its scripts.
///
/// Many sites render with a JavaScript framework and send the page's data
/// along with the HTML. Reading it there is more reliable than reading the
/// markup, and it is the same page a browser receives.

final _flightPush = RegExp(
  r'self\.__next_f\.push\(\[1,"((?:[^"\\]|\\.)*)"\]\)',
);

/// The data a Next.js page streams in `self.__next_f.push` calls, joined in
/// order. Empty when the page has none.
String nextFlightData(String html) => tracedSync(
  'parse flight ${html.length ~/ 1024}KB',
  () => _flightData(html),
);

String _flightData(String html) {
  final out = StringBuffer();
  for (final m in _flightPush.allMatches(html)) {
    try {
      out.write(jsonDecode('"${m.group(1)}"') as String);
    } on FormatException {
      // One damaged chunk should not hide the rest.
    }
  }
  return out.toString();
}

/// Decodes the JSON object or array that starts at [start] in [text].
/// Null when there is no well-formed value there.
Object? jsonValueAt(String text, int start) {
  if (start < 0 || start >= text.length) return null;
  final open = text[start];
  if (open != '{' && open != '[') return null;
  var depth = 0;
  var inString = false;
  for (var i = start; i < text.length; i++) {
    final c = text.codeUnitAt(i);
    if (inString) {
      if (c == 0x5C) {
        i++; // skip the escaped character
      } else if (c == 0x22) {
        inString = false;
      }
      continue;
    }
    if (c == 0x22) {
      inString = true;
    } else if (c == 0x7B || c == 0x5B) {
      depth++;
    } else if (c == 0x7D || c == 0x5D) {
      depth--;
      if (depth == 0) {
        try {
          return jsonDecode(text.substring(start, i + 1));
        } on FormatException {
          return null;
        }
      }
    }
  }
  return null;
}

/// Every JSON object in [text] that begins with [prefix] (for example
/// `{"id":`), decoded. Objects that do not decode are skipped.
List<Map<String, Object?>> jsonObjectsStartingWith(String text, String prefix) {
  final out = <Map<String, Object?>>[];
  var at = text.indexOf(prefix);
  while (at >= 0) {
    final value = jsonValueAt(text, at);
    if (value is Map<String, Object?>) out.add(value);
    at = text.indexOf(prefix, at + 1);
  }
  return out;
}

/// Reads `field:"…"` from a JavaScript object literal (not JSON: keys are
/// bare). Returns the first one in [text], unescaped. Null when absent.
String? jsStringField(String text, String field) {
  final m = RegExp('(?:^|[{,])$field:"((?:[^"\\\\]|\\\\.)*)"').firstMatch(text);
  if (m == null) return null;
  return unescapeJs(m.group(1)!);
}

/// Reads `field:<number>` from a JavaScript object literal.
num? jsNumberField(String text, String field) {
  final m = RegExp('(?:^|[{,])$field:(-?[0-9.]+(?:e[+-]?[0-9]+)?)')
      .firstMatch(text);
  return m == null ? null : num.tryParse(m.group(1)!);
}

/// Reads `field:!0` / `field:!1` / `field:true` / `field:false`.
bool? jsBoolField(String text, String field) {
  final m = RegExp('(?:^|[{,])$field:(!0|!1|true|false)').firstMatch(text);
  if (m == null) return null;
  return m.group(1) == '!0' || m.group(1) == 'true';
}

/// Unescapes the body of a JavaScript string literal.
String unescapeJs(String body) {
  try {
    return jsonDecode('"$body"') as String;
  } on FormatException {
    // JavaScript allows escapes JSON does not (\x41, \'); handle those.
    return body
        .replaceAllMapped(
          RegExp(r'\\x([0-9a-fA-F]{2})'),
          (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)),
        )
        .replaceAllMapped(
          RegExp(r'\\u([0-9a-fA-F]{4})'),
          (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)),
        )
        .replaceAll(r'\n', '\n')
        .replaceAllMapped(RegExp(r'\\(.)'), (m) => m.group(1)!);
  }
}
