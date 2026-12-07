import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.s),
            child: TextField(
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search titles',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: EmptyPanel(
              icon: Icons.search,
              title: 'Search needs a source',
              message:
                  'Once a source is installed, this searches every source you have selected.',
            ),
          ),
        ],
      ),
    );
  }
}
