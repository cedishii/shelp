import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../sources/api/registry.dart';

/// Which sources Discover shows. An empty set means all sources.
final sourceFilterProvider = NotifierProvider<SourceFilter, Set<String>>(
  SourceFilter.new,
);

class SourceFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void selectAll() => state = const {};

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
  }
}

/// The label for the button that opens the picker.
String sourceFilterLabel(Set<String> selected, SourceRegistry registry) {
  if (selected.isEmpty) return 'All sources';
  if (selected.length == 1) {
    return registry.byId(selected.first)?.info.name ?? '1 source';
  }
  return '${selected.length} sources';
}

Future<void> showSourcePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const SourcePickerSheet(),
  );
}

/// Searchable, multi-select list of sources. Built to stay usable with a
/// hundred or more sources.
class SourcePickerSheet extends ConsumerStatefulWidget {
  const SourcePickerSheet({super.key});

  @override
  ConsumerState<SourcePickerSheet> createState() => _SourcePickerSheetState();
}

class _SourcePickerSheetState extends ConsumerState<SourcePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final registry = ref.watch(sourceRegistryProvider);
    final selected = ref.watch(sourceFilterProvider);
    final filter = ref.read(sourceFilterProvider.notifier);

    final q = _query.trim().toLowerCase();
    final matches = registry.all
        .where((s) => q.isEmpty || s.info.name.toLowerCase().contains(q))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: Gap.xl,
        right: Gap.xl,
        bottom: MediaQuery.viewInsetsOf(context).bottom + Gap.l,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sources', style: text.titleLarge),
            const SizedBox(height: Gap.m),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search sources',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: Gap.s),
            CheckboxListTile(
              value: selected.isEmpty,
              onChanged: (_) => filter.selectAll(),
              title: Text('All sources', style: text.titleMedium),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
            Divider(color: c.line),
            Flexible(
              child: matches.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: Gap.xxl),
                      child: Text(
                        registry.isEmpty
                            ? 'No sources are installed yet.'
                            : 'No source matches "$_query".',
                        style: text.bodyMedium?.copyWith(color: c.muted),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final info = matches[index].info;
                        return CheckboxListTile(
                          value: selected.contains(info.id),
                          onChanged: (_) => filter.toggle(info.id),
                          title: Text(info.name, style: text.titleMedium),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
