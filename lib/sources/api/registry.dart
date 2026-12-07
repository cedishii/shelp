import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Sources compiled into the app. Asura is added in milestone 1.
List<Source> builtInSources() => const [];

final sourceRegistryProvider =
    Provider<SourceRegistry>((ref) => SourceRegistry(builtInSources()));
