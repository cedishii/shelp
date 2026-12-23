import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../core/trace.dart';
import '../../sources/api/models.dart';

/// Chapter pages kept on the phone, apart from covers. Large enough for a
/// few chapters, so going back a chapter or reopening one costs nothing.
final pageCache = CacheManager(
  Config(
    'shelpPages',
    stalePeriod: const Duration(days: 14),
    maxNrOfCacheObjects: 600,
  ),
);

/// Downloads [pages] into [pageCache] before they are drawn, one after
/// another in reading order, so the first page is not slowed by the ones
/// after it. A download already running or done is not repeated; failures
/// are left for the page itself to show and retry.
void warmPages(Iterable<PageImage> pages) {
  unawaited(() async {
    for (final page in pages.toList()) {
      try {
        await traced(
          'warm ${page.url.split('/').last}',
          () => pageCache.getSingleFile(page.url, headers: page.headers),
        );
      } catch (_) {
        // The page shows its own failure when it is reached.
      }
    }
  }());
}
