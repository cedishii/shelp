import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/series_widgets.dart';
import '../../core/chapter_number.dart';
import '../../core/title_normalizer.dart';
import '../../data/db/database.dart';
import '../../data/repos/providers.dart';
import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../../sources/api/source.dart';
import '../reader/reader_screen.dart';
import '../sources/source_picker.dart';

/// Other source listings already linked to this title.
final linkedListingsProvider =
    StreamProvider.family<List<SourceEntryRow>, TitleRef>(
      (ref, title) =>
          ref.watch(libraryRepoProvider).watchLinked(title.sourceId, title.key),
    );

/// One listing found on another source.
typedef _Candidate = ({Source source, SeriesSummary series, bool sameName});

/// Shows the sites that carry this title. Picking one links it to this title
/// (library state, read marks and position are shared) and then either opens
/// [chapterNumber] there, when reading, or the title page.
Future<void> showOtherSites(
  BuildContext context, {
  required TitleRef title,
  required SeriesDetails details,
  double? chapterNumber,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => _OtherSites(
        title: title,
        details: details,
        chapterNumber: chapterNumber,
        scroll: scroll,
      ),
    ),
  );
}

class _OtherSites extends ConsumerStatefulWidget {
  const _OtherSites({
    required this.title,
    required this.details,
    required this.chapterNumber,
    required this.scroll,
  });

  final TitleRef title;
  final SeriesDetails details;
  final double? chapterNumber;
  final ScrollController scroll;

  @override
  ConsumerState<_OtherSites> createState() => _OtherSitesState();
}

class _OtherSitesState extends ConsumerState<_OtherSites> {
  late final _query = TextEditingController(text: widget.details.name);
  late Future<List<_Candidate>> _found = _search(widget.details.name);
  bool _busy = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Set<String> get _names => {
    for (final n in [widget.details.name, ...widget.details.alternativeNames])
      normalizeTitle(n),
  };

  /// Asks every other switched-on source at once. A source without search is
  /// asked for the series page its address would most likely have.
  Future<List<_Candidate>> _search(String query) async {
    final names = {..._names, normalizeTitle(query)};
    final others = ref
        .read(activeSourcesProvider)
        .where((s) => s.info.id != widget.title.sourceId);

    Future<List<_Candidate>> ask(Source source) async {
      try {
        final List<SeriesSummary> found;
        if (source.info.supportsSearch) {
          found = (await source.search(query)).items.take(4).toList();
        } else {
          final d = await source.details(slugOf(query));
          found = [
            SeriesSummary(
              key: d.key,
              name: d.name,
              url: d.url,
              coverUrl: d.coverUrl,
            ),
          ];
        }
        return [
          for (final s in found)
            (
              source: source,
              series: s,
              sameName: names.contains(normalizeTitle(s.name)),
            ),
        ];
      } on SourceException {
        // Not found there, or the source is having trouble: leave it out.
        return const [];
      }
    }

    final all = (await Future.wait(others.map(ask))).expand((l) => l).toList();
    // Exact name matches first, then by source.
    all.sort((a, b) {
      if (a.sameName != b.sameName) return a.sameName ? -1 : 1;
      return a.source.info.name.compareTo(b.source.info.name);
    });
    return all;
  }

  Future<void> _pick(String sourceId, String key) async {
    if (_busy) return;
    final registry = ref.read(sourceRegistryProvider);
    final source = registry.byId(sourceId);
    if (source == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    try {
      final library = ref.read(libraryRepoProvider);
      final here = registry.byId(widget.title.sourceId);
      final titleId = await library.ensureTitle(
        widget.title.sourceId,
        here?.info.name ?? widget.title.sourceId,
        widget.details,
      );
      final target = (sourceId: sourceId, key: key);
      final details = await ref.read(titleDetailsProvider(target).future);
      await library.linkListing(
        titleId: titleId,
        sourceId: sourceId,
        sourceName: source.info.name,
        details: details,
      );

      final number = widget.chapterNumber;
      if (number != null) {
        final chapters = await ref.read(chaptersProvider(target).future);
        final match = chapters
            .where((c) => c.number == number && !c.locked)
            .firstOrNull;
        navigator.pop();
        if (match != null) {
          router.pushReplacement(readerPath(sourceId, key, match.key));
          return;
        }
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Chapter ${formatChapterNumber(number)} is not open on '
              '${source.info.name}. Showing its chapters instead.',
            ),
          ),
        );
      } else {
        navigator.pop();
      }
      router.push('/title/$sourceId/${Uri.encodeComponent(key)}');
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(describeFailure(error).message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final registry = ref.watch(sourceRegistryProvider);
    final linked =
        ref.watch(linkedListingsProvider(widget.title)).value ?? const [];
    final linkedKeys = {for (final e in linked) '${e.sourceId}/${e.sourceKey}'};

    Widget row({
      required String sourceId,
      required String key,
      required String name,
      required String? coverUrl,
      required String detail,
    }) => ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: kTouchTarget + Gap.l,
      leading: SizedBox(width: 44, child: CoverImage(url: coverUrl)),
      title: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(detail),
      trailing: Icon(
        widget.chapterNumber != null ? Icons.menu_book : Icons.chevron_right,
      ),
      onTap: _busy ? null : () => _pick(sourceId, key),
    );

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: ListView(
        controller: widget.scroll,
        padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.l, Gap.xl, Gap.xxl),
        children: [
          Text('Read on another site', style: text.titleLarge),
          const SizedBox(height: Gap.xs),
          Text(
            widget.chapterNumber == null
                ? 'Pick a site to see this title there. Your library list, read chapters and place carry over.'
                : 'Pick a site to open Chapter ${formatChapterNumber(widget.chapterNumber!)} there. Your place and read chapters carry over.',
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
          if (_busy) ...[
            const SizedBox(height: Gap.m),
            const LinearProgressIndicator(),
          ],
          if (linked.isNotEmpty) ...[
            const SizedBox(height: Gap.l),
            Text('Linked', style: text.titleMedium),
            for (final e in linked)
              row(
                sourceId: e.sourceId,
                key: e.sourceKey,
                name: e.name,
                coverUrl: e.coverUrl,
                detail: registry.byId(e.sourceId)?.info.name ?? e.sourceId,
              ),
          ],
          const SizedBox(height: Gap.l),
          TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              if (value.trim().isEmpty) return;
              setState(() => _found = _search(value.trim()));
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              helperText: 'Not found? Try another name the series goes by.',
            ),
          ),
          const SizedBox(height: Gap.m),
          FutureBuilder<List<_Candidate>>(
            future: _found,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(Gap.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final found = [
                for (final f in snap.data ?? const <_Candidate>[])
                  if (!linkedKeys.contains(
                    '${f.source.info.id}/${f.series.key}',
                  ))
                    f,
              ];
              if (found.isEmpty) {
                return Text(
                  'No other site turned up this name.',
                  style: text.bodyMedium?.copyWith(color: c.muted),
                );
              }
              return Column(
                children: [
                  for (final f in found)
                    row(
                      sourceId: f.source.info.id,
                      key: f.series.key,
                      name: f.series.name,
                      coverUrl: f.series.coverUrl,
                      detail: [
                        f.source.info.name,
                        if (f.series.latestChapterNumber != null)
                          'Ch. ${formatChapterNumber(f.series.latestChapterNumber!)}',
                        if (f.sameName) 'Same name',
                      ].join(' · '),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The address form most sites give a series: "Solo Leveling: Ragnarok" ->
/// "solo-leveling-ragnarok".
String slugOf(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r"['’]"), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
