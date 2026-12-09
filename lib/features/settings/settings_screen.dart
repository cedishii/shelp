import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/settings/settings_controller.dart';
import '../../app/theme/tokens.dart';
import '../../core/comic_kind.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final percent = (settings.textScale * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(Gap.xl),
        children: [
          Text('Theme', style: text.titleMedium),
          const SizedBox(height: Gap.m),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (set) => controller.setThemeMode(set.first),
          ),
          const SizedBox(height: Gap.xxl),
          Row(
            children: [
              Expanded(child: Text('Text size', style: text.titleMedium)),
              Text(
                '$percent%',
                style: text.labelLarge?.copyWith(color: c.muted),
              ),
            ],
          ),
          Slider(
            value: settings.textScale,
            min: kMinTextScale,
            max: kMaxTextScale,
            divisions: 9,
            label: '$percent%',
            semanticFormatterCallback: (value) =>
                '${(value * 100).round()} percent',
            onChanged: controller.setTextScale,
          ),
          Container(
            padding: const EdgeInsets.all(Gap.l),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(Radii.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sample title', style: text.titleLarge),
                const SizedBox(height: Gap.xs),
                Text(
                  'Chapter 12 · updated 2 hours ago',
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xxl),
          Text('Reader', style: text.titleMedium),
          for (final kind in ComicKind.values) ...[
            const SizedBox(height: Gap.m),
            Text(
              kind == ComicKind.manga
                  ? 'Manga (pages turn right to left)'
                  : kind.label,
              style: text.bodyMedium?.copyWith(color: c.muted),
            ),
            const SizedBox(height: Gap.s),
            SegmentedButton<ReaderMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ReaderMode.vertical,
                  label: Text('Scrolling'),
                ),
                ButtonSegment(value: ReaderMode.paged, label: Text('Pages')),
              ],
              selected: {settings.readerModeFor(kind)},
              onSelectionChanged: (set) =>
                  controller.setReaderMode(set.first, kind: kind),
            ),
          ],
          const SizedBox(height: Gap.xxl),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Sources', style: text.titleMedium),
            subtitle: const Text('Switch sources on or off'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/sources'),
          ),
        ],
      ),
    );
  }
}
