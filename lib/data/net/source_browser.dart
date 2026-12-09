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
  ///
  /// With [waitFor], a CSS selector, the page is read once its own scripts
  /// have put a matching element in it (or after a few seconds, whichever
  /// comes first). For sites that fill in part of a page after loading, such
  /// as a chapter list.
  Future<String> getPage(String sourceId, Uri url, {String? waitFor});
}

/// Whether a loaded page is a verification page instead of the content.
///
/// Ordinary pages behind the same protection also load a small script from
/// its "challenge-platform" folder, so that folder alone proves nothing. A
/// verification page is recognised by its title or by the options block and
/// widget only it carries.
bool looksLikeChallenge({required String title, required String html}) {
  final t = title.toLowerCase();
  return t.contains('just a moment') ||
      t.contains('attention required') ||
      t.contains('verify you are human') ||
      html.contains('_cf_chl_opt') ||
      html.contains('cf-turnstile');
}
