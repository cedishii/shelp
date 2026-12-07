import 'package:flutter/material.dart';

import '../../app/widgets/common.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: 'Archive'),
        Expanded(
          child: EmptyPanel(
            icon: Icons.inventory_2_outlined,
            title: 'Nothing finished yet',
            message:
                'Mark a title as completed and it moves here, with its history kept.',
          ),
        ),
      ],
    );
  }
}
