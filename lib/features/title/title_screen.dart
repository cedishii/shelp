import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/tokens.dart';
import '../../app/widgets/common.dart';
import '../../app/widgets/series_widgets.dart';
import '../../data/db/tables.dart';
import '../../core/chapter_order.dart';
import '../../data/repos/providers.dart';
import '../../data/repos/reading_repo.dart';
import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../reader/reader_screen.dart';
import 'other_sites.dart';

/// Opens the title page for a catalog item.
void openTitle(BuildContext context, CatalogItem item) {
  context.push(
    '/title/${item.sourceId}/${Uri.encodeComponent(item.series.key)}',
    extra: item.series,
  );
}

class TitleScreen extends ConsumerWidget {
  const TitleScreen({
    super.key,
    required this.sourceId,
    required this.seriesKey,
    this.summary,
  });

  final String sourceId;
  final String seriesKey;

  /// What the list already knew, shown at once while details load.
  final SeriesSummary? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = (sourceId: sourceId, key: seriesKey);
    final details = ref.watch(titleDetailsProvider(title));
    final bookmarked = ref.watch(bookmarkedProvider(title)).value ?? false;
    final sourceName =
        ref.watch(sourceRegistryProvider).byId(sourceId)?.info.name ?? sourceId;

    Future<void> toggleBookmark() async {
      final loaded = details.value;
      if (loaded == null) return;
      final repo = ref.read(libraryRepoProvider);
      final id = await repo.ensureTitle(sourceId, sourceName, loaded);
      await repo.setBookmarked(id, !bookmarked);
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Gap.m),
            child: ShelpIconButton(
              icon: bookmarked ? Icons.bookmark : Icons.bookmark_border,
              label: bookmarked ? 'Remove bookmark' : 'Bookmark',
              onPressed: toggleBookmark,
            ),
          ),
        ],
      ),
      body: details.when(
        loading: () => _Body(
          title: title,
          name: summary?.name ?? '',
          coverUrl: summary?.coverUrl,
          sourceName: sourceName,
          loading: true,
        ),
        error: (error, _) => FailurePanel(
          error: error,
          onRetry: () => ref.invalidate(titleDetailsProvider(title)),
        ),
        data: (d) => _Body(
          title: title,
          name: d.name,
          coverUrl: d.coverUrl,
          sourceName: sourceName,
          details: d,
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.title,
    required this.name,
    required this.coverUrl,
    required this.sourceName,
    this.details,
    this.loading = false,
  });

  final TitleRef title;
  final String name;
  final String? coverUrl;
  final String sourceName;
  final SeriesDetails? details;
  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final d = details;

    final facts = [
      if (d?.status != null) _capitalize(d!.status!),
      if (d?.type != null) _capitalize(d!.type!),
      if (d?.chapterCount != null) '${d!.chapterCount} chapters',
    ].join(' · ');
    final people = {
      if (d?.author != null) d!.author!,
      if (d?.artist != null) d!.artist!,
    }.join(' · ');

    // Chapters are only asked for once the title itself has loaded.
    final chapters = d == null ? null : ref.watch(chaptersProvider(title));
    final all = chapters?.value ?? const <ChapterInfo>[];
    // Until the full list is here, show the newest few the listing gave us.
    final rows = all.isNotEmpty ? all : (d?.previewChapters ?? const []);
    final failure = chapters != null && chapters.hasError
        ? chapters.error
        : null;
    final readKeys =
        ref.watch(readKeysProvider(title)).value ?? const <String>{};
    // Only which chapter the user is on matters here. The page within it
    // changes every second while reading, and this page sits under the
    // reader, so it would otherwise rebuild the whole chapter list each time.
    final position = ref.watch(
      readingPositionProvider(title).select(
        (p) => switch (p.value) {
          null => null,
          final v => (
            sourceId: v.sourceId,
            chapterKey: v.chapterKey,
            chapterNumber: v.chapterNumber,
          ),
        },
      ),
    );

    void open(ChapterInfo chapter) {
      if (chapter.locked) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('This chapter is locked on the source.'),
            ),
          );
        return;
      }
      context.push(readerPath(title.sourceId, title.key, chapter.key));
    }

    // Continue where the user stopped, or start at the first chapter. The
    // place may have been left on a linked site; then the chapter with the
    // same number here is the one to continue.
    final current = position == null
        ? null
        : position.sourceId == title.sourceId
        ? all.where((c) => c.key == position.chapterKey).firstOrNull
        : position.chapterNumber == null
        ? null
        : all.where((c) => c.number == position.chapterNumber).firstOrNull;
    final first = inReadingOrder(all).where((c) => !c.locked).firstOrNull;

    final header = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(width: 116, child: CoverImage(url: coverUrl)),
          const SizedBox(width: Gap.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: ShelpType.display(24)),
                if (facts.isNotEmpty) ...[
                  const SizedBox(height: Gap.s),
                  Text(facts, style: text.bodyMedium?.copyWith(color: c.muted)),
                ],
                if (people.isNotEmpty) ...[
                  const SizedBox(height: Gap.xs),
                  Text(
                    people,
                    style: text.bodyMedium?.copyWith(color: c.muted),
                  ),
                ],
                const SizedBox(height: Gap.xs),
                Text(
                  'On $sourceName',
                  style: text.bodySmall?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
      if (d != null) ...[
        const SizedBox(height: Gap.l),
        if (current != null || first != null) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => open(current ?? first!),
              icon: const Icon(Icons.play_arrow),
              label: Text(
                current != null
                    ? 'Continue ${current.numberText}'
                    : 'Start reading',
              ),
            ),
          ),
          const SizedBox(height: Gap.s),
        ],
        _LibraryActions(title: title, sourceName: sourceName, details: d),
        const SizedBox(height: Gap.s),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => showOtherSites(context, title: title, details: d),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Read on another site'),
          ),
        ),
      ],
      if (loading)
        const Padding(
          padding: EdgeInsets.only(top: Gap.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (d != null) ...[
        if (d.genres.isNotEmpty) ...[
          const SizedBox(height: Gap.xl),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              for (final genre in d.genres)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.m,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(Radii.pill),
                  ),
                  child: Text(genre, style: text.bodySmall),
                ),
            ],
          ),
        ],
        if (d.description != null) ...[
          const SizedBox(height: Gap.xl),
          Text(d.description!, style: text.bodyMedium),
        ],
        if (d.alternativeNames.isNotEmpty) ...[
          const SizedBox(height: Gap.xl),
          Text('Also known as', style: text.titleMedium),
          const SizedBox(height: Gap.xs),
          Text(
            d.alternativeNames.join('\n'),
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
        ],
        if (rows.isNotEmpty) ...[
          const SizedBox(height: Gap.xl),
          Text(
            all.isNotEmpty ? '${all.length} chapters' : 'Latest chapters',
            style: text.titleMedium,
          ),
          const SizedBox(height: Gap.xs),
        ],
      ],
    ];

    final footer = <Widget>[
      if (chapters != null && chapters.isLoading)
        Padding(
          padding: const EdgeInsets.only(top: Gap.l),
          child: Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: Gap.m),
              Expanded(
                child: Text(
                  'Loading every chapter',
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
              ),
            ],
          ),
        ),
      if (failure != null)
        _ChaptersFailure(
          error: failure,
          onVerify: failure is ChallengeRequired
              ? () async {
                  await context.push(
                    '/verify',
                    extra: (url: failure.url, sourceName: sourceName),
                  );
                  ref.invalidate(chaptersProvider(title));
                }
              : null,
          onRetry: () => ref.invalidate(chaptersProvider(title)),
        ),
    ];

    const side = EdgeInsets.symmetric(horizontal: Gap.xl);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: side.copyWith(top: Gap.s),
          sliver: SliverList.list(children: header),
        ),
        SliverPadding(
          padding: side,
          sliver: SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (_, i) => _ChapterRow(
              chapter: rows[i],
              read: readKeys.contains(readKeyOf(rows[i])),
              current: identical(rows[i], current),
              // The newest few shown while the list loads cannot be opened
              // until the list is here.
              onTap: all.isEmpty ? null : () => open(rows[i]),
            ),
          ),
        ),
        SliverPadding(
          padding: side.copyWith(bottom: Gap.xxl),
          sliver: SliverList.list(children: footer),
        ),
      ],
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    this.read = false,
    this.current = false,
    this.onTap,
  });

  final ChapterInfo chapter;
  final bool read;

  /// The chapter the user stopped in.
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final date = chapter.uploadedAt?.toLocal();
    final faded = read && !current;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: kTouchTarget),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: Gap.s),
        child: Row(
          children: [
            Expanded(
              child: Text(
                chapter.numberText,
                style: text.labelLarge?.copyWith(
                  color: current ? c.accent : (faded ? c.muted : null),
                ),
              ),
            ),
            if (date != null)
              Text(
                '${date.year}-${_two(date.month)}-${_two(date.day)}',
                style: text.bodySmall?.copyWith(color: c.muted),
              ),
            if (chapter.locked) ...[
              const SizedBox(width: Gap.s),
              Icon(
                Icons.lock_outline,
                size: 18,
                color: c.muted,
                semanticLabel: 'Locked',
              ),
            ] else if (read) ...[
              const SizedBox(width: Gap.s),
              Icon(
                Icons.check,
                size: 18,
                color: c.muted,
                semanticLabel: 'Read',
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}

/// Why the full chapter list is missing, and the way forward.
class _ChaptersFailure extends StatelessWidget {
  const _ChaptersFailure({
    required this.error,
    required this.onRetry,
    this.onVerify,
  });

  final Object error;
  final VoidCallback onRetry;

  /// Set when the source asks for a verification the user can complete.
  final VoidCallback? onVerify;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final f = describeFailure(error);
    return Container(
      margin: const EdgeInsets.only(top: Gap.l),
      padding: const EdgeInsets.all(Gap.l),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            onVerify != null
                ? 'Verification needed for the chapter list'
                : 'Could not load the chapter list',
            style: text.titleMedium,
          ),
          const SizedBox(height: Gap.xs),
          Text(
            onVerify != null
                ? 'The source wants a quick browser check. You do it once, then the chapters load.'
                : '${f.title}. ${f.message}',
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: Gap.m),
          FilledButton(
            onPressed: onVerify ?? onRetry,
            child: Text(onVerify != null ? 'Open verification' : 'Try again'),
          ),
        ],
      ),
    );
  }
}

const _statusLabels = {
  ReadingStatus.reading: 'Reading',
  ReadingStatus.onHold: 'On hold',
  ReadingStatus.dropped: 'Dropped',
  ReadingStatus.completed: 'Completed',
};

/// The library controls of a title: which list it is in, and the visible
/// Mark as completed button that sends it to Archive.
class _LibraryActions extends ConsumerWidget {
  const _LibraryActions({
    required this.title,
    required this.sourceName,
    required this.details,
  });

  final TitleRef title;
  final String sourceName;
  final SeriesDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(readingStatusProvider(title)).value;

    Future<void> setStatus(ReadingStatus? next) async {
      final repo = ref.read(libraryRepoProvider);
      final id = await repo.ensureTitle(title.sourceId, sourceName, details);
      await repo.setStatus(id, next);
      if (!context.mounted) return;
      final message = switch (next) {
        null => 'Removed from your library',
        ReadingStatus.completed => 'Marked as completed. It is in Archive now',
        _ => 'Moved to ${_statusLabels[next]}',
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> choose() async {
      final picked = await showModalBottomSheet<(ReadingStatus?,)>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in ReadingStatus.values)
                  ListTile(
                    title: Text(_statusLabels[option]!),
                    subtitle: option == ReadingStatus.completed
                        ? const Text('Moves the title to Archive')
                        : null,
                    trailing: option == status ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(context, (option,)),
                  ),
                if (status != null)
                  ListTile(
                    title: const Text('Remove from library'),
                    onTap: () => Navigator.pop(context, (null,)),
                  ),
              ],
            ),
          ),
        ),
      );
      if (picked != null && picked.$1 != status) await setStatus(picked.$1);
    }

    return Wrap(
      spacing: Gap.m,
      runSpacing: Gap.s,
      children: [
        OutlinedButton.icon(
          onPressed: choose,
          icon: Icon(status == null ? Icons.add : Icons.expand_more),
          label: Text(
            status == null ? 'Add to library' : _statusLabels[status]!,
          ),
        ),
        if (status != ReadingStatus.completed)
          FilledButton.tonalIcon(
            onPressed: () => setStatus(ReadingStatus.completed),
            icon: const Icon(Icons.check),
            label: const Text('Mark as completed'),
          ),
      ],
    );
  }
}
