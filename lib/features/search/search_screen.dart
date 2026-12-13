import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../data/repos/providers.dart';
import '../../app/widgets/shelf_tabs.dart';
import '../../sources/api/registry.dart';
import '../discover/discover_screen.dart';
import '../sources/source_picker.dart';
import '../title/title_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

/// How long typing must pause before the sources are asked.
const searchPause = Duration(milliseconds: 450);

/// Results start from this many characters; shorter names match too much.
const _minLength = 3;

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _field = TextEditingController();
  final _focus = FocusNode();
  String _query = '';
  Timer? _pause;

  /// The last results shown, kept on screen while the next ones load.
  ({String query, SectionResult result})? _last;

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _typed(String value) {
    _pause?.cancel();
    final query = value.trim();
    if (query.length < _minLength) {
      if (_query.isNotEmpty) setState(() => _query = '');
      return;
    }
    _pause = Timer(searchPause, () {
      if (mounted) setState(() => _query = query);
    });
  }

  /// Empties the field and keeps the keyboard up, to type the next name.
  void _clear() {
    _pause?.cancel();
    _field.clear();
    _focus.requestFocus();
    setState(() {
      _query = '';
      _last = null;
    });
  }

  void _submitted(String value) {
    _pause?.cancel();
    setState(() => _query = value.trim());
  }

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
              controller: _field,
              focusNode: _focus,
              autofocus: true,
              textInputAction: TextInputAction.search,
              // Results follow the typing; search on the keyboard skips the
              // pause.
              onChanged: _typed,
              onSubmitted: _submitted,
              decoration: InputDecoration(
                hintText:
                    'Search in ${sourceFilterLabel(selected, registry).toLowerCase()}',
                prefixIcon: const Icon(Icons.search),
                // Only while there is something to clear.
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _field,
                  builder: (_, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close),
                          onPressed: _clear,
                        ),
                ),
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
        message: 'Start typing a name; results show as you type. Other names a series goes by work too, where the source knows them.',
      );
    }
    final result = ref.watch(searchProvider(_query));
    final last = _last;
    return result.when(
      // The previous results stay while the next load, under a thin bar,
      // so the list does not flash on every pause in typing.
      loading: () => last == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LinearProgressIndicator(minHeight: 2),
                Expanded(child: _grid(last.query, last.result)),
              ],
            ),
      error: (error, _) => FailurePanel(
        error: error,
        onRetry: () => ref.invalidate(sourceSearchProvider),
      ),
      data: (data) {
        _last = (query: _query, result: data);
        if (!data.loading) return _grid(_query, data);
        // Some sites have answered; the bar stays for the others.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LinearProgressIndicator(minHeight: 2),
            Expanded(child: _grid(_query, data)),
          ],
        );
      },
    );
  }

  Widget _grid(String query, SectionResult data) {
    final shelf = ref.watch(shelfProvider);
    final items = [
      for (final item in data.items)
        if (shelfFor(ref, item.sourceId, item.series.type) == shelf) item,
    ];
    final elsewhere = data.items.length - items.length;
    if (items.isEmpty && data.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return EmptyPanel(
        icon: Icons.search_off,
        title: 'No results',
        message: elsewhere == 0
            ? 'Nothing matched "$query" in the selected sources.'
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
  }
}
