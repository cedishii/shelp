import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../data/repos/library_repo.dart';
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
    this.firstBadge,
  });

  /// A label for the first title, the one with the latest activity.
  final String? firstBadge;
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
        final saved = [
          for (final s in all)
            if (shelfFor(ref, s.entry.sourceId, s.title.type ?? s.entry.type) ==
                shelf)
              s,
        ];
        return saved.isEmpty
            ? empty
            : SeriesGrid(
                children: [
                  for (final (i, s) in saved.indexed)
                    SeriesCard(
                      badge: i == 0 ? firstBadge : null,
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
      },
    );
  }
}
