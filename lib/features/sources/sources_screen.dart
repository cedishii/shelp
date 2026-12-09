import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../sources/api/registry.dart';
import 'source_picker.dart';

/// Every installed source with a switch. A source that is off is left out of
/// Discover and search; nothing saved from it is lost.
class SourcesScreen extends ConsumerStatefulWidget {
  const SourcesScreen({super.key});

  @override
  ConsumerState<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends ConsumerState<SourcesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final hidden = ref.watch(hiddenSourcesProvider);
    final q = _query.trim().toLowerCase();
    final sources = ref
        .watch(sourceRegistryProvider)
        .all
        .where((s) => q.isEmpty || s.info.name.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Sources')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.s),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Find a source',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
            child: Text(
              'Switch a source off to remove it from Discover and search. Titles you saved from it stay in your library.',
              style: text.bodySmall?.copyWith(color: c.muted),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: Gap.s, bottom: Gap.xxl),
              children: [
                for (final source in sources)
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Gap.xl,
                    ),
                    title: Text(source.info.name),
                    subtitle: Text(
                      Uri.parse(source.info.baseUrl).host,
                      style: text.bodySmall?.copyWith(color: c.muted),
                    ),
                    value: !hidden.contains(source.info.id),
                    onChanged: (on) => ref
                        .read(hiddenSourcesProvider.notifier)
                        .setHidden(source.info.id, !on),
                  ),
                if (sources.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Gap.xl),
                    child: Text(
                      'No source matches.',
                      style: text.bodyMedium?.copyWith(color: c.muted),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
