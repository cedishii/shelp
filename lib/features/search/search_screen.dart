import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../data/repos/providers.dart';
import '../../app/widgets/shelf_tabs.dart';
import '../../core/comic_kind.dart';
import '../../sources/api/registry.dart';
import '../discover/discover_screen.dart';
import '../sources/source_picker.dart';
import '../title/title_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final registry = ref.watch(sourceRegistryProvider);
    final selected = ref.watch(sourceFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.s),
            child: TextField(
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText:
                    'Search in ${sourceFilterLabel(selected, registry).toLowerCase()}',
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          const ShelfTabs(),
          const SizedBox(height: Gap.s),
          Expanded(child: _results(registry)),
        ],
      ),
    );
  }

  Widget _results(SourceRegistry registry) {
    if (registry.isEmpty) {
      return const EmptyPanel(
        icon: Icons.search,
        title: 'Search needs a source',
        message: 'Once a source is installed, this searches every source you have selected.',
      );
    }
    if (_query.isEmpty) {
      return const EmptyPanel(
        icon: Icons.search,
        title: 'Find a title',
        message: 'Type a name and press search. Other names a series goes by work too, where the source knows them.',
      );
    }
    final result = ref.watch(searchProvider(_query));
    return result.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => FailurePanel(
        error: error,
        onRetry: () => ref.invalidate(searchProvider(_query)),
      ),
      data: (data) {
        final shelf = ref.watch(shelfProvider);
        final items = [
          for (final item in data.items)
            if (kindOf(item.series.type) == shelf) item,
        ];
        final elsewhere = data.items.length - items.length;
        if (items.isEmpty) {
          return EmptyPanel(
            icon: Icons.search_off,
            title: 'No results',
            message: elsewhere == 0
                ? 'Nothing matched "$_query" in the selected sources.'
                : 'Nothing on this shelf. $elsewhere matched on the other shelf; switch above to see them.',
          );
        }
        return SeriesGrid(
          children: [
            for (final item in items)
              SeriesCard(
                name: item.series.name,
                detail: seriesDetailLine(item),
                coverUrl: item.series.coverUrl,
                onTap: () => openTitle(context, item),
              ),
          ],
        );
      },
    );
  }
}
