import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../data/db/tables.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  ReadingStatus _segment = ReadingStatus.reading;

  static const _empty = {
    ReadingStatus.reading: (
      'Nothing in progress',
      'Start any chapter and the title is added here automatically, with your place saved as you read.',
    ),
    ReadingStatus.onHold: (
      'Nothing on hold',
      'Titles you pause are kept here with their progress.',
    ),
    ReadingStatus.dropped: (
      'Nothing dropped',
      'Titles you stop reading are kept here, in case you change your mind.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (title, message) = _empty[_segment]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(title: 'Library'),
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
          child: EmptyPanel(
            icon: Icons.collections_bookmark_outlined,
            title: title,
            message: message,
          ),
        ),
      ],
    );
  }
}
