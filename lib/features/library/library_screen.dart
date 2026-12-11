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
      'Start a chapter and its title shows up here. Titles you are caught up on wait in Bookmarks and come back when a new chapter is out.',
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
            readingList: _segment == ReadingStatus.reading,
            onRefresh: () => checkNewChapters(context, ref),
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
