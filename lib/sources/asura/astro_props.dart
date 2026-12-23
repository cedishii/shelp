import 'dart:convert';

import 'package:html/parser.dart' as html;

import '../../core/trace.dart';

/// Reads the data a page built with the Astro framework embeds for its
/// interactive components.
///
/// Each `<astro-island>` element names its component and carries that
/// component's data in a `props` attribute. Returns the decoded data of every
/// island, grouped by component name, in page order.
Map<String, List<Map<String, Object?>>> readAstroIslands(String page) =>
    tracedSync('parse astro ${page.length ~/ 1024}KB', () => _read(page));

Map<String, List<Map<String, Object?>>> _read(String page) {
  final result = <String, List<Map<String, Object?>>>{};
  final document = html.parse(page);
  for (final island in document.querySelectorAll('astro-island')) {
    final url = island.attributes['component-url'];
    final props = island.attributes['props'];
    if (url == null || props == null || props.isEmpty) continue;

    final Object? raw;
    try {
      raw = jsonDecode(props);
    } on FormatException {
      continue;
    }
    if (raw is! Map) continue;

    final name = url.split('/').last.split('.').first;
    final decoded = <String, Object?>{
      for (final entry in raw.entries)
        entry.key as String: decodeAstroValue(entry.value),
    };
    result.putIfAbsent(name, () => []).add(decoded);
  }
  return result;
}

/// Astro writes every value as a `[type, value]` pair: type 0 is a plain value
/// or object, type 1 is a list. Anything else is passed through as written.
Object? decodeAstroValue(Object? encoded) {
  if (encoded is List && encoded.isNotEmpty && encoded.first is int) {
    final type = encoded.first as int;
    final value = encoded.length > 1 ? encoded[1] : null;
    if (type == 0) {
      if (value is Map) {
        return <String, Object?>{
          for (final entry in value.entries)
            entry.key as String: decodeAstroValue(entry.value),
        };
      }
      return value;
    }
    if (type == 1 && value is List) {
      return [for (final item in value) decodeAstroValue(item)];
    }
    return value;
  }
  return encoded;
}
