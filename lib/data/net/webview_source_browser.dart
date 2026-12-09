import 'dart:async';
import 'dart:convert';

import 'package:webview_flutter/webview_flutter.dart';

import '../../sources/api/exceptions.dart';
import 'source_browser.dart';

/// Reads a web view's current page: its title and its HTML.
Future<({String title, String html})> readPage(WebViewController view) async {
  final title = await view.getTitle() ?? '';
  final raw = await view.runJavaScriptReturningResult(
    'document.documentElement.outerHTML',
  );
  return (title: title, html: decodeScriptString(raw));
}

/// Android hands a script's string result back as a JSON string literal.
String decodeScriptString(Object? raw) {
  if (raw is! String) return '';
  if (raw.startsWith('"')) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is String) return decoded;
    } on FormatException {
      // Not a literal after all; use it as it is.
    }
  }
  return raw;
}

/// Reads pages with an off-screen web view. It shares cookies with the
/// verification screen, so a check the user completed there counts here.
class WebViewSourceBrowser implements SourceBrowser {
  WebViewSourceBrowser({
    this.minInterval = const Duration(milliseconds: 900),
    this.timeout = const Duration(seconds: 30),
    this.challengeGrace = const Duration(seconds: 8),
  });

  /// Shortest gap between two page loads.
  final Duration minInterval;
  final Duration timeout;

  /// How long a verification page may stay up before the user is asked. Some
  /// checks finish by themselves in a normal browser within a few seconds.
  final Duration challengeGrace;

  WebViewController? _view;
  Future<void> _queue = Future<void>.value();
  DateTime? _last;

  @override
  Future<String> getPage(String sourceId, Uri url, {String? waitFor}) {
    // One page at a time, spaced out.
    final result = _queue.then((_) async {
      final last = _last;
      if (last != null) {
        final wait = minInterval - DateTime.now().difference(last);
        if (wait > Duration.zero) await Future<void>.delayed(wait);
      }
      try {
        return await _load(sourceId, url, waitFor);
      } finally {
        _last = DateTime.now();
      }
    });
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// How long to wait for the element asked for with `waitFor`.
  static const _waitForLimit = Duration(seconds: 10);

  Future<String> _load(String sourceId, Uri url, String? waitFor) async {
    final view = _view ??= WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
    final done = Completer<String>();
    Timer? grace;

    void fail(SourceException e) {
      if (!done.isCompleted) done.completeError(e);
    }

    await view.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) async {
          if (done.isCompleted) return;
          final page = await readPage(view);
          if (done.isCompleted || page.html.isEmpty) return;
          if (looksLikeChallenge(title: page.title, html: page.html)) {
            // Wait briefly in case the check passes without input and the
            // real page loads (which finishes again). Otherwise hand over to
            // the user.
            grace ??= Timer(
              challengeGrace,
              () => fail(ChallengeRequired(sourceId, url: url.toString())),
            );
            return;
          }
          grace?.cancel();
          if (waitFor == null) {
            done.complete(page.html);
            return;
          }
          // Let the page's own scripts fill it in, checking a few times a
          // second, then read whatever is there.
          final check =
              'document.querySelector(${jsonEncode(waitFor)}) !== null';
          final until = DateTime.now().add(_waitForLimit);
          while (!done.isCompleted && DateTime.now().isBefore(until)) {
            final found = await view.runJavaScriptReturningResult(check);
            if (found == true || found.toString() == 'true') break;
            await Future<void>.delayed(const Duration(milliseconds: 300));
          }
          if (done.isCompleted) return;
          final filled = await readPage(view);
          if (!done.isCompleted) done.complete(filled.html);
        },
        onHttpError: (error) {
          final asked = error.request?.uri;
          if (asked != null && asked.path != url.path) return; // a sub-resource
          final status = error.response?.statusCode ?? 0;
          // 403 and 503 are how a verification page arrives; the page content
          // decides that.
          if (status == 404) fail(SourceNotFound(sourceId, url.toString()));
          if (status == 429) fail(RateLimited(sourceId));
          if (status >= 500 && status != 503) {
            fail(SourceOffline(sourceId, 'HTTP $status'));
          }
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame != true) return;
          fail(SourceOffline(sourceId, error.description));
        },
      ),
    );

    try {
      await view.loadRequest(url);
      return await done.future.timeout(
        timeout,
        onTimeout: () => throw SourceOffline(sourceId, 'Timed out'),
      );
    } finally {
      grace?.cancel();
      // Leave the page so nothing keeps running in the background.
      await view.setNavigationDelegate(NavigationDelegate());
      unawaited(view.loadRequest(Uri.parse('about:blank')));
    }
  }
}
