import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/widgets/shelf_tabs.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../data/db/tables.dart';
import '../../data/repos/providers.dart';
import 'saved_titles.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  ReadingStatus _segment = ReadingStatus.reading;

  static const _empty = {
    ReadingStatus.reading: (
      'Nothing in progress',
      'Open a title and tap Add to library. Once the reader is built, starting a chapter will add it here by itself.',
    ),
    ReadingStatus.onHold: (
      'Nothing on hold',
      'Open a title, tap its library button and choose On hold.',
    ),
    ReadingStatus.dropped: (
      'Nothing dropped',
      'Open a title, tap its library button and choose Dropped. It stays here in case you change your mind.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (title, message) = _empty[_segment]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(title: 'Library'),
        const ShelfTabs(),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.m),
          child: SegmentedButton<ReadingStatus>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: ReadingStatus.reading,
                label: Text('Reading'),
              ),
              ButtonSegment(
                value: ReadingStatus.onHold,
                label: Text('On hold'),
              ),
              ButtonSegment(
                value: ReadingStatus.dropped,
                label: Text('Dropped'),
              ),
            ],
            selected: {_segment},
            onSelectionChanged: (set) => setState(() => _segment = set.first),
          ),
        ),
        Expanded(
          child: SavedTitles(
            titles: ref.watch(libraryListProvider(_segment)),
            // Reading is ordered by when each title was last read.
            firstBadge: _segment == ReadingStatus.reading
                ? 'Recently viewed'
                : null,
            onRetry: () => ref.invalidate(libraryListProvider(_segment)),
            empty: EmptyPanel(
              icon: Icons.collections_bookmark_outlined,
              title: title,
              message: message,
            ),
          ),
        ),
      ],
    );
  }
}
