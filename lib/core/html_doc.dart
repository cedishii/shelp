import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

import 'trace.dart';

/// Parses a whole page, with a timing line when tracing.
Document parseHtml(String page) =>
    tracedSync('parse html ${page.length ~/ 1024}KB', () => html.parse(page));
