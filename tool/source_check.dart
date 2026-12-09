// Live check of a built-in source over plain HTTP. Run by hand when a
// source looks broken:
//
//   dart run tool/source_check.dart <source id>
//
// for example `mgeko`, `vortex`, `manhuatop`, `manhuaplus`. A source that
// needs the browser session reports that and stops there. It makes a handful
// of polite requests to the real site and reports which parts still parse.
// It is not part of `flutter test`.
import 'dart:io';

import 'package:shelp/data/net/source_browser.dart';
import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/built_in.dart';

/// No browser here: a page that needs one is reported, not opened.
class _NoBrowser implements SourceBrowser {
  @override
  Future<String> getPage(String sourceId, Uri url, {String? waitFor}) async =>
      throw ChallengeRequired(sourceId, url: url.toString());
}

Future<void> main(List<String> args) async {
  final all = builtInSources(DioSourceHttp(), _NoBrowser());
  final source = all.where((s) => s.info.id == args.firstOrNull).firstOrNull;
  if (source == null) {
    stderr.writeln(
      'usage: dart run tool/source_check.dart '
      '<${all.map((s) => s.info.id).join('|')}>',
    );
    exit(64);
  }
  var failed = false;

  Future<void> step(String name, Future<String> Function() run) async {
    try {
      stdout.writeln('ok    $name: ${await run()}');
    } on SourceException catch (e) {
      failed = true;
      stdout.writeln('FAIL  $name: $e');
    }
  }

  String? key;
  for (final section in source.info.sections) {
    await step(section.name, () async {
      final page = await source.browse(BrowseRequest(section: section));
      if (section == CatalogSection.latest && page.items.isNotEmpty) {
        key = page.items.first.key;
      }
      final covers = page.items.where((s) => s.coverUrl != null).length;
      final numbered = page.items
          .where((s) => s.latestChapterNumber != null)
          .length;
      return '${page.items.length} titles, $covers covers, '
          '$numbered with a chapter number, more pages: ${page.hasMore}';
    });
  }

  await step('latest, page 2', () async {
    final page = await source.browse(
      const BrowseRequest(section: CatalogSection.latest, page: 2),
    );
    return '${page.items.length} titles';
  });

  if (source.info.supportsSearch) {
    await step('search', () async {
      final page = await source.search('the');
      final authors = page.items.where((s) => s.author != null).length;
      return '${page.items.length} titles, $authors with an author';
    });
  }

  if (key != null) {
    await step('details', () async {
      final d = await source.details(key!);
      return '${d.alternativeNames.length} other names, '
          'author: ${d.author != null}, type: ${d.type}, status: ${d.status}, '
          '${d.genres.length} genres, cover: ${d.coverUrl != null}, '
          'description: ${d.description?.length ?? 0} characters';
    });

    List<ChapterInfo> chapters = const [];
    await step('chapters', () async {
      chapters = await source.chapters(key!);
      final numbered = chapters.where((c) => c.number != null).length;
      final dated = chapters.where((c) => c.uploadedAt != null).length;
      return '${chapters.length} chapters, $numbered numbered, $dated dated';
    });

    // The earliest open chapter: early chapters are the ones least often paid.
    final open = chapters.where((c) => !c.locked).toList()
      ..sort((a, b) => (a.number ?? 1e9).compareTo(b.number ?? 1e9));
    if (open.isNotEmpty) {
      await step('pages of ${open.first.numberText}', () async {
        final pages = await source.pages(key!, open.first.key);
        final hosts = pages.map((p) => Uri.parse(p.url).host).toSet();
        final sized = pages.where((p) => p.height != null).length;
        return '${pages.length} pages on $hosts, $sized with a size';
      });
    }
    final locked = chapters.where((c) => c.locked).length;
    stdout.writeln('      $locked locked chapters');
  }

  exit(failed ? 1 : 0);
}
