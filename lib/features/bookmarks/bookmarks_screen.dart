import 'package:flutter/material.dart';

import '../../app/widgets/common.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: 'Bookmarks'),
        Expanded(
          child: EmptyPanel(
            icon: Icons.bookmark_border,
            title: 'No bookmarks yet',
            message:
                'Bookmark a title to save it for later. Bookmarks are separate from what you are reading.',
          ),
        ),
      ],
    );
  }
}
