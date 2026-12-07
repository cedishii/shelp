import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../sources/api/registry.dart';
import '../sources/source_picker.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ShelpColors.of(context);
    final registry = ref.watch(sourceRegistryProvider);
    final selected = ref.watch(sourceFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: 'shelp',
          actions: [
            ShelpIconButton(
              icon: Icons.search,
              label: 'Search',
              onPressed: () => context.push('/search'),
            ),
            ShelpIconButton(
              icon: Icons.person_outline,
              label: 'Profile',
              onPressed: () => context.push('/profile'),
            ),
            ShelpIconButton(
              icon: Icons.tune,
              label: 'Settings',
              onPressed: () => context.push('/settings'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.m),
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => showSourcePicker(context),
              icon: const Icon(Icons.layers_outlined, size: 20),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      sourceFilterLabel(selected, registry),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: Gap.xs),
                  const Icon(Icons.expand_more, size: 20),
                ],
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: c.ink,
                side: BorderSide(color: c.line),
                minimumSize: const Size(kTouchTarget, kTouchTarget),
                textStyle: Theme.of(context).textTheme.labelLarge,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ),
        const Expanded(
          child: EmptyPanel(
            icon: Icons.explore_outlined,
            title: 'Nothing to discover yet',
            message:
                'Titles appear here once a source is installed. The first source arrives with the next milestone.',
          ),
        ),
      ],
    );
  }
}
