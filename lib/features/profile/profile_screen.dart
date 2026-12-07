import 'package:flutter/material.dart';

import '../../app/widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const EmptyPanel(
        icon: Icons.person_outline,
        title: 'Your reading, in one place',
        message:
            'Reading stats, and backup and restore of your library, will live here.',
      ),
    );
  }
}
