import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/comic_kind.dart';
import '../settings/settings_controller.dart';
import '../theme/tokens.dart';

/// The Manhwa & Manhua / Manga switch. One choice for the whole app: Discover,
/// Search and the library lists all show the same shelf, and it is remembered.
class ShelfTabs extends ConsumerWidget {
  const ShelfTabs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelf = ref.watch(settingsProvider.select((s) => s.shelf));
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, 0),
      child: SegmentedButton<ComicKind>(
        showSelectedIcon: false,
        segments: [
          for (final kind in ComicKind.values)
            ButtonSegment(value: kind, label: Text(kind.label)),
        ],
        selected: {shelf},
        onSelectionChanged: (set) =>
            ref.read(settingsProvider.notifier).setShelf(set.first),
      ),
    );
  }
}

/// The shelf currently chosen.
final shelfProvider = Provider<ComicKind>(
  (ref) => ref.watch(settingsProvider.select((s) => s.shelf)),
);
