import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/net/source_browser.dart';
import 'package:shelp/data/net/webview_source_browser.dart';

void main() {
  test('a script result quoted by the web view is unquoted', () {
    expect(
      decodeScriptString(r'"<html>\n<p class=\"a\">hi</p></html>"'),
      '<html>\n<p class="a">hi</p></html>',
    );
  });

  test('a plain or missing script result is kept as it is', () {
    expect(decodeScriptString('<html></html>'), '<html></html>');
    expect(decodeScriptString('"broken'), '"broken');
    expect(decodeScriptString(null), '');
    expect(decodeScriptString(12), '');
  });

  test('verification pages are told apart from content', () {
    expect(
      looksLikeChallenge(title: 'Just a moment...', html: '<html></html>'),
      isTrue,
    );
    expect(
      looksLikeChallenge(
        title: 'Some site',
        html: '<script src="/cdn-cgi/challenge-platform/x.js"></script>',
      ),
      isTrue,
    );
    expect(
      looksLikeChallenge(
        title: 'Ashen Crown Chapter 3',
        html: '<astro-island props="{}"></astro-island>',
      ),
      isFalse,
    );
  });
}
