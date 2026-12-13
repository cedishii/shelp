import 'dart:async';
import 'dart:convert';

import 'package:webview_flutter/webview_flutter.dart';

import '../../sources/api/exceptions.dart';
import 'net_errors.dart';
import 'request_lane.dart';
import 'source_browser.dart';
import 'verification_notes.dart';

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
    required this.notes,
    this.minInterval = const Duration(milliseconds: 900),
    this.timeout = const Duration(seconds: 30),
    this.backgroundTimeout = const Duration(seconds: 15),
    this.challengeGrace = const Duration(seconds: 8),
  });

  /// Shortest gap between two page loads.
  final Duration minInterval;
  final Duration timeout;

  /// The same for background pages, which a page the user opens may wait
  /// behind.
  final Duration backgroundTimeout;

  /// How long a verification page may stay up before the user is asked. Some
  /// checks finish by themselves in a normal browser within a few seconds.
  final Duration challengeGrace;

  WebViewController? _view;

  /// One page at a time, spaced out, the user's pages first.
  late final _lane = RequestLane(minInterval: minInterval);

  /// Stops the background page loading now, if one is.
  void Function()? _setAside;

  /// Sites whose verification waits for the user.
  final VerificationNotes notes;

  @override
  Future<String> getPage(String sourceId, Uri url, {String? waitFor}) {
    final background = isBackgroundRequest;
    // A page the user waits for does not wait for background work.
    if (!background) _setAside?.call();
    return _lane.run(() async {
      if (background && notes.isAsking(url.host)) {
        throw ChallengeRequired(sourceId, url: url.toString());
      }
      try {
        final page = await _load(sourceId, url, waitFor, background);
        notes.passed(url.host);
        return page;
      } on ChallengeRequired {
        notes.asked(url.host);
        rethrow;
      }
    }, background: background);
  }

  /// How long to wait for the element asked for with `waitFor`.
  static const _waitForLimit = Duration(seconds: 12);

  Future<String> _load(
    String sourceId,
    Uri url,
    String? waitFor,
    bool background,
  ) async {
    final view = _view ??= WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
    final done = Completer<String>();
    Timer? grace;
    Timer? looking;
    var busy = false;

    void fail(SourceException e) {
      if (!done.isCompleted) done.completeError(e);
    }

    if (background) _setAside = () => fail(SetAside(sourceId));

    Future<bool> holds(String condition) async {
      final answer = await view.runJavaScriptReturningResult(condition);
      return answer == true || answer.toString() == 'true';
    }

    // Reads the page as soon as its HTML is there. Waiting for it to finish
    // loading would mean waiting, and paying, for every picture and advert
    // on it.
    Future<void> look() async {
      if (busy || done.isCompleted) return;
      busy = true;
      try {
        final arrived = await holds(
          "location.protocol.startsWith('http') && "
          "document.readyState !== 'loading'",
        );
        if (!arrived) return;
        final page = await readPage(view);
        if (done.isCompleted || page.html.isEmpty) return;
        if (looksLikeChallenge(title: page.title, html: page.html)) {
          // Wait briefly in case the check passes without input and the
          // real page loads. Otherwise hand over to the user.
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
        final check = 'document.querySelector(${jsonEncode(waitFor)}) !== null';
        final until = DateTime.now().add(_waitForLimit);
        while (!done.isCompleted && DateTime.now().isBefore(until)) {
          if (await holds(check)) break;
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
        if (done.isCompleted) return;
        final filled = await readPage(view);
        if (!done.isCompleted) done.complete(filled.html);
      } catch (_) {
        // The page was changing under the script; the next look tells.
      } finally {
        busy = false;
      }
    }

    await view.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) => look(),
        onHttpError: (error) {
          final asked = error.request?.uri;
          if (asked != null && asked.path != url.path) return; // a sub-resource
          final status = error.response?.statusCode ?? 0;
          // 403 and 503 are how a verification page arrives; the page content
          // decides that.
          if (status == 404) fail(SourceNotFound(sourceId, url.toString()));
          if (status == 429) fail(RateLimited(sourceId));
          if (status >= 500 && status != 503) {
            fail(
              SourceOffline.because(
                OfflineReason.siteError,
                sourceId,
                'HTTP $status',
              ),
            );
          }
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame != true) return;
          final reason = switch (offlineReasonFrom(error.description)) {
            OfflineReason.unknown => switch (error.errorType) {
              WebResourceErrorType.hostLookup => OfflineReason.addressNotFound,
              WebResourceErrorType.timeout => OfflineReason.timedOut,
              WebResourceErrorType.failedSslHandshake => OfflineReason.insecure,
              WebResourceErrorType.connect ||
              WebResourceErrorType.io => OfflineReason.cut,
              _ => OfflineReason.unknown,
            },
            final known => known,
          };
          fail(SourceOffline.because(reason, sourceId, error.description));
        },
      ),
    );

    try {
      await view.loadRequest(url);
      looking = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => look(),
      );
      final limit = background ? backgroundTimeout : timeout;
      return await done.future.timeout(
        limit,
        onTimeout: () => throw SourceOffline.because(
          OfflineReason.timedOut,
          sourceId,
          'No answer in ${limit.inSeconds} s',
        ),
      );
    } finally {
      if (background) _setAside = null;
      looking?.cancel();
      grace?.cancel();
      // Leave the page so nothing keeps running in the background.
      await view.setNavigationDelegate(NavigationDelegate());
      unawaited(view.loadRequest(Uri.parse('about:blank')));
    }
  }
}
