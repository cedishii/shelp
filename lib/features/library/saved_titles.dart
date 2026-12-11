import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../data/repos/library_repo.dart';
import '../../data/repos/providers.dart';
import '../../app/widgets/shelf_tabs.dart';
import '../../sources/api/registry.dart';

/// A list of saved titles as a cover grid, or [empty] when there are none.
/// Tapping a cover opens its title page, where its list can be changed.
class SavedTitles extends ConsumerWidget {
  const SavedTitles({
    super.key,
    required this.titles,
    required this.empty,
    required this.onRetry,
    this.readingList = false,
    this.onRefresh,
  });

  /// Whether this is the Reading list, with its own order and labels: the
  /// title read last, then new chapters, then the rest.
  final bool readingList;

  /// What pulling the list down does; nothing when null.
  final Future<void> Function()? onRefresh;
  final AsyncValue<List<SavedTitle>> titles;
  final EmptyPanel empty;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registry = ref.watch(sourceRegistryProvider);
    final shelf = ref.watch(shelfProvider);
    return titles.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => FailurePanel(error: error, onRetry: onRetry),
      data: (all) {
        // Ordered after the shelf is picked, so each shelf has its own first.
        final onShelf = [
          for (final s in all)
            if (shelfFor(ref, s.entry.sourceId, s.title.type ?? s.entry.type) ==
                shelf)
              s,
        ];
        if (onShelf.isEmpty) return empty;
        final saved = readingList ? readingOrder(onShelf) : onShelf;
        final grid = SeriesGrid(
          children: [
            for (final (i, s) in saved.indexed)
              SeriesCard(
                badge: !readingList
                    ? null
                    : s.newChapter
                    ? 'New chapter'
                    : i == 0
                    ? 'Recently viewed'
                    : null,
                name: s.title.name,
                detail:
                    registry.byId(s.entry.sourceId)?.info.name ??
                    s.entry.sourceId,
                coverUrl: s.title.coverUrl,
                onTap: () => context.push(
                  '/title/${s.entry.sourceId}/${Uri.encodeComponent(s.entry.sourceKey)}',
                ),
              ),
          ],
        );
        final refresh = onRefresh;
        return refresh == null
            ? grid
            : RefreshIndicator(onRefresh: refresh, child: grid);
      },
    );
  }
}

/// Looks for new chapters because the user asked, and says what came of it.
Future<void> checkNewChapters(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref.read(newChaptersProvider).check(asked: true);
  final found = switch (result.found) {
    0 => 'No new chapters',
    1 => '1 title has a new chapter. It is in Reading',
    final n => '$n titles have a new chapter. They are in Reading',
  };
  final failed = switch (result.failed) {
    0 => '',
    _ when result.needsVerification =>
      '. ${result.failed} not checked: a site wants its browser check. Open a '
          'title from it to do that',
    final n => '. $n not checked: the site did not answer',
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$found$failed.')));
}
