import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../data/repos/providers.dart';
import '../../sources/api/registry.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider);
    final registry = ref.watch(sourceRegistryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(title: 'Bookmarks'),
        Expanded(
          child: bookmarks.when(
            loading: () => const SizedBox.shrink(),
            error: (error, _) => FailurePanel(
              error: error,
              onRetry: () => ref.invalidate(bookmarksProvider),
            ),
            data: (saved) => saved.isEmpty
                ? const EmptyPanel(
                    icon: Icons.bookmark_border,
                    title: 'No bookmarks yet',
                    message: 'Bookmark a title to save it for later. Bookmarks are separate from what you are reading.',
                  )
                : SeriesGrid(
                    children: [
                      for (final s in saved)
                        SeriesCard(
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
                  ),
          ),
        ),
      ],
    );
  }
}
