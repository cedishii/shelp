import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/plain_text.dart';

void main() {
  test('text without tags is only trimmed', () {
    expect(plainText('  A hunter rises. <3 '), 'A hunter rises. <3');
  });

  test('markup pasted into a description is dropped', () {
    const raw =
        '<ol class="scrollerInner" role="list"><li id="m-1">'
        '<div class="message" role="article"><div class="contents">'
        'Awakeners, beings with exceptional abilities, exist in this world.'
        '</div></div></li></ol>';
    expect(
      plainText(raw),
      'Awakeners, beings with exceptional abilities, exist in this world.',
    );
  });

  test('paragraphs and line breaks are kept, blank runs squeezed', () {
    expect(
      plainText('<p>First&nbsp;part.</p><p></p><p></p><p>Second<br>line</p>'),
      'First part.\n\nSecond\nline',
    );
  });

  test('scripts and styles are not text', () {
    expect(
      plainText('<style>p{}</style><p>Story</p><script>x()</script>'),
      'Story',
    );
  });
}
