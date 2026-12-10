import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

/// A description as plain text.
///
/// Some sites store a series description as HTML, sometimes pasted from
/// elsewhere with all its markup. Tags are dropped, line and paragraph breaks
/// are kept, and runs of blank lines are squeezed. Text without tags is only
/// trimmed.
String plainText(String raw) {
  if (!raw.contains('<') || !raw.contains('>')) return raw.trim();
  final buffer = StringBuffer();
  void walk(Node node) {
    if (node is Text) {
      buffer.write(node.text);
      return;
    }
    if (node is! Element) {
      node.nodes.forEach(walk);
      return;
    }
    final tag = node.localName;
    if (tag == 'script' || tag == 'style') return;
    if (tag == 'br') {
      buffer.write('\n');
      return;
    }
    node.nodes.forEach(walk);
    if (_blocks.contains(tag)) buffer.write('\n');
  }

  html.parseFragment(raw).nodes.forEach(walk);
  return buffer
      .toString()
      .replaceAll(' ', ' ')
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

const _blocks = {
  'p',
  'div',
  'li',
  'ol',
  'ul',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'blockquote',
  'section',
  'article',
};
