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

final class SourceOffline extends SourceException {
  const SourceOffline(super.sourceId, [super.detail]);
}

final class SourceNotFound extends SourceException {
  const SourceNotFound(super.sourceId, [super.detail]);
}
