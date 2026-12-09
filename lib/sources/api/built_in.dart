import '../../data/net/source_browser.dart';
import '../../data/net/source_http.dart';
import '../asura/asura_source.dart';
import '../madara/madara_source.dart';
import '../manhuatop/manhuatop_source.dart';
import '../mgeko/mgeko_source.dart';
import '../mistscans/mistscans_source.dart';
import '../vortex/vortex_source.dart';
import 'source.dart';

/// Sources compiled into the app.
List<Source> builtInSources(SourceHttp http, SourceBrowser browser) => [
  AsuraSource(http, browser: browser),
  MgekoSource(http),
  MadaraSource(toonily, http, browser: browser),
  VortexSource(http),
  ManhuaTopSource(http),
  MadaraSource(manhuaPlus, http, browser: browser),
  MistScansSource(browser),
];
