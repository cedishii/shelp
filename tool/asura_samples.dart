// Checks the chapter parsing against a chapter page saved from a browser:
//
//   dart run tool/asura_samples.dart <series-slug> samples/chapter.html
//
// The slug is the series name as the site writes it in addresses, without the
// trailing code (for example "some-series"). One request is made to the site's
// search to find the series; the chapter page itself is read from the file.
// Saved pages stay in samples/, which is not committed.
import 'dart:io';

import 'package:shelp/data/net/source_browser.dart';
import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/asura/asura_source.dart';

class _FileBrowser implements SourceBrowser {
  _FileBrowser(this.path);
  final String path;
  final List<Uri> asked = [];

  @override
  Future<String> getPage(String sourceId, Uri url, {String? waitFor}) {
    asked.add(url);
    return File(path).readAsString();
  }
}

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln('usage: dart run tool/asura_samples.dart <slug> <file>');
    exit(64);
  }
  final browser = _FileBrowser(args[1]);
  final source = AsuraSource(DioSourceHttp(), browser: browser);
  try {
    final chapters = await source.chapters(args[0]);
    final locked = chapters.where((c) => c.locked).length;
    final dated = chapters.where((c) => c.uploadedAt != null).length;
    stdout.writeln('asked for: ${browser.asked.first}');
    stdout.writeln(
      'chapters:  ${chapters.length} '
      '(${chapters.last.numberText} to ${chapters.first.numberText}), '
      '$locked locked, $dated dated',
    );

    final free = chapters.firstWhere((c) => !c.locked);
    final pages = await source.pages(args[0], free.key);
    final sized = pages.where((p) => p.width != null && p.height != null);
    final tallest = sized.fold(0, (n, p) => p.height! > n ? p.height! : n);
    stdout.writeln(
      'pages:     ${pages.length} in the saved chapter, '
      '${sized.length} with sizes, tallest $tallest px',
    );
    stdout.writeln(
      'hosts:     ${pages.map((p) => Uri.parse(p.url).host).toSet()}',
    );
  } on SourceException catch (e) {
    stdout.writeln('FAIL  $e');
    exit(1);
  }
  exit(0);
}
