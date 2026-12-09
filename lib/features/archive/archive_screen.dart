import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/widgets/shelf_tabs.dart';

import '../../app/widgets/common.dart';
import '../../data/db/tables.dart';
import '../../data/repos/providers.dart';
import '../library/saved_titles.dart';

class ArchiveScreen extends ConsumerWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = libraryListProvider(ReadingStatus.completed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(title: 'Archive'),
        const ShelfTabs(),
        Expanded(
          child: SavedTitles(
            titles: ref.watch(list),
            onRetry: () => ref.invalidate(list),
            empty: const EmptyPanel(
              icon: Icons.inventory_2_outlined,
              title: 'Nothing finished yet',
              message: 'Open a title and tap Mark as completed. It moves here, and you can move it back any time.',
            ),
          ),
        ),
      ],
    );
  }
}
