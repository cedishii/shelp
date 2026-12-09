import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/net/source_browser.dart';
import '../../data/net/source_http.dart';
import '../../data/net/webview_source_browser.dart';
import '../asura/asura_source.dart';
import '../madara/madara_source.dart';
import '../mgeko/mgeko_source.dart';
import 'source.dart';

/// Every source the app knows about, by id.
///
/// Built-in sources are listed in [builtInSources]. Template and user-added
/// sources will be merged in from the database (milestone 4).
class SourceRegistry {
  SourceRegistry(Iterable<Source> sources) {
    for (final source in sources) {
      final id = source.info.id;
      if (_byId.containsKey(id)) {
        throw ArgumentError('Two sources share the id "$id"');
      }
      _byId[id] = source;
    }
  }

  final Map<String, Source> _byId = {};

  List<Source> get all => List.unmodifiable(_byId.values);

  Source? byId(String id) => _byId[id];

  bool get isEmpty => _byId.isEmpty;
}

/// Sources compiled into the app.
List<Source> builtInSources(SourceHttp http, SourceBrowser browser) => [
  AsuraSource(http, browser: browser),
  MgekoSource(http),
  MadaraSource(toonily, http, browser: browser),
];

final sourceHttpProvider = Provider<SourceHttp>((ref) => DioSourceHttp());

/// The app's browser session, for pages that are only shown to a browser.
final sourceBrowserProvider = Provider<SourceBrowser>(
  (ref) => WebViewSourceBrowser(),
);

final sourceRegistryProvider = Provider<SourceRegistry>(
  (ref) => SourceRegistry(
    builtInSources(
      ref.watch(sourceHttpProvider),
      ref.watch(sourceBrowserProvider),
    ),
  ),
);
