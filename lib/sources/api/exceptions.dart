/// Failures a source reports. Screens choose their message and action by type.
sealed class SourceException implements Exception {
  const SourceException(this.sourceId, [this.detail]);

  final String sourceId;
  final String? detail;

  @override
  String toString() =>
      '$runtimeType($sourceId${detail == null ? '' : ': $detail'})';
}

/// The site wants a browser verification. The user completes it in the in-app
/// browser; the app never solves it.
final class ChallengeRequired extends SourceException {
  const ChallengeRequired(String sourceId, {required this.url, String? detail})
    : super(sourceId, detail);

  /// The page to open for the user.
  final String url;
}

/// A paid or early-access chapter. Shown as locked and not opened.
final class ChapterLocked extends SourceException {
  const ChapterLocked(super.sourceId, [super.detail]);
}

/// The page no longer parses: the site changed and the source needs an update.
final class SourceChanged extends SourceException {
  const SourceChanged(super.sourceId, [super.detail]);
}

final class RateLimited extends SourceException {
  const RateLimited(super.sourceId, [super.detail]);
}

/// Why a site could not be reached, as far as the phone can tell.
enum OfflineReason {
  /// The phone has no working connection.
  noInternet,

  /// The site's address could not be looked up: offline, or the network
  /// blocks the site.
  addressNotFound,

  /// The site did not answer in time.
  timedOut,

  /// The connection was refused or cut.
  cut,

  /// The secure connection failed, as on a network with a sign-in page.
  insecure,

  /// The site answered with a server error.
  siteError,

  unknown,
}

final class SourceOffline extends SourceException {
  const SourceOffline(super.sourceId, [super.detail])
    : reason = OfflineReason.unknown;

  const SourceOffline.because(this.reason, String sourceId, [String? detail])
    : super(sourceId, detail);

  final OfflineReason reason;
}

/// A background request stopped to let a page the user opened go first.
/// Nothing is wrong with the site.
final class SetAside extends SourceException {
  const SetAside(super.sourceId, [super.detail]);
}

final class SourceNotFound extends SourceException {
  const SourceNotFound(super.sourceId, [super.detail]);
}
