// Live check of the Asura source. Run by hand when the source looks broken:
//
//   dart run tool/asura_check.dart
//
// It makes a handful of polite requests to the real site and reports which
// parts still parse. It is not part of `flutter test`.
import 'dart:io';

import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/asura/asura_source.dart';

Future<void> main() async {
  final source = AsuraSource(DioSourceHttp());
  var failed = false;

  Future<void> step(String name, Future<String> Function() run) async {
    try {
      stdout.writeln('ok    $name: ${await run()}');
    } on SourceException catch (e) {
      failed = true;
      stdout.writeln('FAIL  $name: $e');
    }
  }

  String? firstKey;
  for (final section in source.info.sections) {
    await step(section.name, () async {
      final page = await source.browse(BrowseRequest(section: section));
      firstKey ??= page.items.isEmpty ? null : page.items.first.key;
      return '${page.items.length} titles, more pages: ${page.hasMore}';
    });
  }

  await step('latest, page 2', () async {
    final page = await source.browse(
      const BrowseRequest(section: CatalogSection.latest, page: 2),
    );
    return '${page.items.length} titles';
  });

  await step('search', () async {
    final page = await source.search('the');
    return '${page.items.length} titles';
  });

  if (firstKey != null) {
    // A fresh instance, so details cannot be answered from memory.
    final cold = AsuraSource(DioSourceHttp());
    await step('details (cold)', () async {
      final d = await cold.details(firstKey!);
      return '${d.alternativeNames.length} other names, '
          'author: ${d.author != null}, '
          '${d.genres.length} genres, '
          '${d.previewChapters.length} preview chapters';
    });
  }

  exit(failed ? 1 : 0);
}
