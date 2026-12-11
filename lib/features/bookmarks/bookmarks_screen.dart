import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/widgets/shelf_tabs.dart';

import '../../app/widgets/common.dart';
import '../../data/repos/providers.dart';
import '../library/saved_titles.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(title: 'Bookmarks'),
        const ShelfTabs(),
        Expanded(
          child: SavedTitles(
            titles: ref.watch(bookmarksProvider),
            onRefresh: () => checkNewChapters(context, ref),
            onRetry: () => ref.invalidate(bookmarksProvider),
            empty: const EmptyPanel(
              icon: Icons.bookmark_border,
              title: 'No bookmarks yet',
              message: 'Bookmark a title to save it for later. Titles you are caught up on also wait here, and go back to Reading when a new chapter is out.',
            ),
          ),
        ),
      ],
    );
  }
}
