import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Covers kept on the phone, apart from reader pages. In one shared cache a
/// chapter or two of pages would push every cover out, to be downloaded
/// again the next time the app opens.
final coverCache = CacheManager(
  Config(
    'shelpCovers',
    stalePeriod: const Duration(days: 60),
    maxNrOfCacheObjects: 800,
  ),
);
