import '../../sources/api/exceptions.dart';

/// How sources read pages that only a real browser is shown.
///
/// The page is loaded in the app's own browser, with the cookies of the
/// session the user has there. If the site asks for a verification, this
/// throws [ChallengeRequired] and the user completes it on the verification
/// screen; nothing here solves or skips a check.
///
/// Pure Dart, so sources and their tests do not depend on a web view.
abstract interface class SourceBrowser {
  /// Returns the HTML of [url] once it has loaded, or throws a
  /// [SourceException].
  Future<String> getPage(String sourceId, Uri url);
}

/// Whether a loaded page is a verification page instead of the content.
bool looksLikeChallenge({required String title, required String html}) {
  final t = title.toLowerCase();
  return t.contains('just a moment') ||
      t.contains('attention required') ||
      t.contains('verify you are human') ||
      html.contains('challenge-platform') ||
      html.contains('cf-chl-') ||
      html.contains('cf-turnstile');
}
