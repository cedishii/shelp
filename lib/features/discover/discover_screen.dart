import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../core/chapter_number.dart';
import '../../data/repos/library_repo.dart';
import '../../data/repos/providers.dart';
import '../../app/widgets/shelf_tabs.dart';
import '../../core/comic_kind.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../sources/source_picker.dart';
import '../title/title_screen.dart';

const _sections = [
  (CatalogSection.trending, 'Trending'),
  (CatalogSection.popular, 'Popular'),
  (CatalogSection.latest, 'Latest updates'),
  (CatalogSection.recentlyAdded, 'Recently added'),
];

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ShelpColors.of(context);
    final registry = ref.watch(sourceRegistryProvider);
    final selected = ref.watch(sourceFilterProvider);

    // Only sections that at least one selected source can provide.
    final offered = ref
        .watch(activeSourcesProvider)
        .where((s) => selected.isEmpty || selected.contains(s.info.id))
        .expand((s) => s.info.sections)
        .toSet();
    final sections = _sections.where((s) => offered.contains(s.$1)).toList();

    Future<void> refresh() async {
      await ref.read(catalogRepoProvider).clear();
      ref.invalidate(sectionProvider);
      if (sections.isNotEmpty) {
        await ref
            .read(sectionProvider(sections.first.$1).future)
            .catchError((Object _) => const SectionResult([], []));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: 'shelp',
          showLogo: true,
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
        const ShelfTabs(),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.m, Gap.xl, Gap.m),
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
        Expanded(
          child: sections.isEmpty
              ? const EmptyPanel(
                  icon: Icons.explore_outlined,
                  title: 'Nothing to discover yet',
                  message: 'Titles appear here once a source is switched on. Check Settings, then Sources.',
                )
              : RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: Gap.xxl),
                    children: [
                      for (final (section, label) in sections)
                        _SectionRow(section: section, label: label),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _SectionRow extends ConsumerWidget {
  const _SectionRow({required this.section, required this.label});

  final CatalogSection section;
  final String label;

  static const double _cardWidth = 116;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final result = ref.watch(sectionProvider(section));
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final rowHeight = _cardWidth * 4 / 3 + 70 * scale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.l, Gap.xl, Gap.m),
          child: Text(label, style: text.titleLarge),
        ),
        SizedBox(
          height: rowHeight,
          child: result.when(
            loading: () => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: Gap.m),
              itemBuilder: (_, _) => const SizedBox(
                width: _cardWidth,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: CoverImage(url: null),
                ),
              ),
            ),
            error: (error, _) {
              final f = describeFailure(error);
              return RetryOnResume(
                error: error,
                onRetry: () => ref.invalidate(sectionProvider(section)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
                  child: Container(
                    padding: const EdgeInsets.all(Gap.l),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(Radii.card),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.title, style: text.titleMedium),
                        const SizedBox(height: Gap.xs),
                        Text(
                          f.message,
                          style: text.bodyMedium?.copyWith(color: c.muted),
                        ),
                        const SizedBox(height: Gap.m),
                        FilledButton(
                          onPressed: () =>
                              ref.invalidate(sectionProvider(section)),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            data: (data) {
              final shelf = ref.watch(shelfProvider);
              // Discover is for finding new titles: what the library already
              // holds is left out, on every site that lists it. Search still
              // finds it.
              final known =
                  ref.watch(knownTitlesProvider).value ?? const KnownTitles();
              final onShelf = [
                for (final item in data.items)
                  if (shelfFor(ref, item.sourceId, item.series.type) == shelf)
                    item,
              ];
              final items = [
                for (final item in onShelf)
                  if (!known.has(item.sourceId, item.series)) item,
              ];
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
                  child: Text(
                    onShelf.isNotEmpty
                        ? 'Everything in this list is already in your library.'
                        : shelf == ComicKind.manga
                        ? 'None of the sources you have on publishes manga.'
                        : 'Nothing on this shelf in this list.',
                    style: text.bodyMedium?.copyWith(color: c.muted),
                  ),
                );
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: Gap.m),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return SizedBox(
                    width: _cardWidth,
                    child: SeriesCard(
                      name: item.series.name,
                      detail: seriesDetailLine(item),
                      coverUrl: item.series.coverUrl,
                      onTap: () => openTitle(context, item),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// "Ch. 116 · Asura Scans", or just the source when the chapter is unknown.
String seriesDetailLine(CatalogItem item) {
  final number = item.series.latestChapterNumber;
  return number == null
      ? item.sourceName
      : 'Ch. ${formatChapterNumber(number)} · ${item.sourceName}';
}
