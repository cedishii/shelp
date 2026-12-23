import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'page_cache.dart';

import '../../app/settings/settings_controller.dart';
import '../../app/theme/tokens.dart';
import '../../app/widgets/series_widgets.dart';
import '../../app/widgets/shelf_tabs.dart';
import '../../core/chapter_number.dart';
import '../../core/chapter_order.dart';
import '../../core/comic_kind.dart';
import '../../core/trace.dart';
import '../../data/db/tables.dart';
import '../../data/repos/library_repo.dart';
import '../../data/repos/providers.dart';
import '../../data/repos/reading_repo.dart';
import '../../sources/api/exceptions.dart';
import '../../sources/api/models.dart';
import '../../sources/api/registry.dart';
import '../title/chapter_row.dart';
import '../title/other_sites.dart';

/// The address of a chapter in the reader.
String readerPath(String sourceId, String seriesKey, String chapterKey) =>
    '/read/$sourceId/${Uri.encodeComponent(seriesKey)}/${Uri.encodeComponent(chapterKey)}';

/// How often the position is written while it keeps changing.
const _saveEvery = Duration(seconds: 1);

/// Reads one chapter. The position is saved about once a second while the
/// user moves, and again when the app is put away or the reader is closed.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    super.key,
    required this.sourceId,
    required this.seriesKey,
    required this.chapterKey,
  });

  final String sourceId;
  final String seriesKey;
  final String chapterKey;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen>
    with WidgetsBindingObserver {
  late final ReadingRepo _reading = ref.read(readingRepoProvider);
  late final LibraryRepo _library = ref.read(libraryRepoProvider);

  TitleRef get _title => (sourceId: widget.sourceId, key: widget.seriesKey);
  ChapterRef get _chapterRef => (
    sourceId: widget.sourceId,
    seriesKey: widget.seriesKey,
    chapterKey: widget.chapterKey,
  );

  // Set once the title and chapter list are known.
  Object? _setupError;
  SeriesDetails? _details;
  ChapterInfo? _chapter;
  List<ChapterInfo> _chapters = const [];
  ChapterNeighbours _around = (previous: null, next: null);
  int _startPage = 0;
  double _startOffset = 0;
  int? _titleId;

  bool _controls = true;

  int _page = 0;
  double _offset = 0;
  int _pageCount = 0;
  bool _markedRead = false;

  /// The first pages of this chapter, and then the next chapter, have been
  /// asked for ahead of time.
  bool _warmed = false;
  bool _nextWarmed = false;

  /// Reaching the end of the newest chapter moved the title to Bookmarks.
  bool _movedToBookmarks = false;

  /// Another chapter was opened from here, so this one no longer decides
  /// which list the title is in.
  bool _wentOn = false;

  Timer? _saveTimer;
  ({int page, double offset})? _unsaved;

  /// Readers open now. Going to another chapter opens the new one before the
  /// old one closes, which must not bring the system bars back or let the
  /// screen sleep.
  static int _readers = 0;

  @override
  void initState() {
    super.initState();
    _readers++;
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Keeps the screen on while reading. Not available in tests.
    WakelockPlus.enable().catchError((_) {});
    _setUp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveTimer?.cancel();
    _save();
    if (--_readers == 0) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      WakelockPlus.disable().catchError((_) {});
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Leaving the app must not lose the last second of reading.
    if (state != AppLifecycleState.resumed) _save();
  }

  Future<void> _setUp() async {
    setState(() => _setupError = null);
    try {
      // The copies from the last visit are enough to start reading. The site
      // is asked meanwhile, and its answer comes in through [_listed].
      final SeriesDetails details =
          await ref.read(savedDetailsProvider(_title).future) ??
          await ref.read(titleDetailsProvider(_title).future);
      ChapterInfo? find(List<ChapterInfo>? list) =>
          list?.where((c) => c.key == widget.chapterKey).firstOrNull;
      var chapters =
          await ref.read(savedChaptersProvider(_title).future) ?? const [];
      final kept = find(chapters);
      if (kept != null && !kept.locked) {
        // The pages first: they are what the user waits for. Asking for them
        // before the chapter list also lets a source that reads both from
        // one page (Asura) load that page once.
        ref.read(chapterPagesProvider(_chapterRef).future).ignore();
      }
      if (kept == null || kept.locked) {
        // Not in the copy, or still locked there: the site decides.
        chapters = await ref.read(chaptersProvider(_title).future);
      }
      final chapter = find(chapters);
      if (chapter == null) {
        throw SourceNotFound(widget.sourceId, 'Chapter ${widget.chapterKey}');
      }
      if (chapter.locked) throw ChapterLocked(widget.sourceId);

      final sourceName =
          ref.read(sourceRegistryProvider).byId(widget.sourceId)?.info.name ??
          widget.sourceId;
      final titleId = await _library.ensureTitle(
        widget.sourceId,
        sourceName,
        details,
      );
      // Starting a chapter puts the title in Reading.
      await _reading.startReading(widget.sourceId, widget.seriesKey);
      final position = await _reading.position(
        widget.sourceId,
        widget.seriesKey,
      );
      if (!mounted) return;
      final site = ref.read(chaptersProvider(_title));
      if (!site.isLoading && !site.hasError && find(site.value) != null) {
        chapters = site.value!;
      }
      setState(() {
        _details = details;
        _chapter = chapter;
        _titleId = titleId;
        _chapters = chapters;
        _around = neighboursOf(chapters, widget.chapterKey);
        // Resume inside this chapter only if this is where the user stopped.
        if (position != null &&
            position.sourceId == widget.sourceId &&
            position.chapterKey == chapter.key) {
          _startPage = position.pageIndex;
          _startOffset = position.pageOffset;
          _page = _startPage;
          _offset = _startOffset;
        }
      });
    } catch (error) {
      if (mounted) setState(() => _setupError = error);
    }
  }

  // --- progress ------------------------------------------------------------

  /// Called by the page views whenever the position changes.
  void _moved(int page, double offset, {required bool atEnd}) {
    _page = page;
    _offset = offset;
    _unsaved = (page: page, offset: offset);
    if (!_nextWarmed && _pageCount > 0 && page + 1 >= _pageCount * 0.4) {
      _warmNext();
    }
    _saveTimer ??= Timer(_saveEvery, _save);
    if (atEnd && !_markedRead) {
      _markedRead = true;
      final chapter = _chapter;
      if (chapter != null) {
        _reading.setRead(widget.sourceId, widget.seriesKey, chapter);
      }
      _checkCaughtUp();
    }
  }

  /// How many pages are fetched before the reader reaches them: the start of
  /// this chapter at once, the start of the next one while reading this.
  static const _warmCount = 4;

  /// Gets the next chapter ready while this one is read, so Next opens
  /// without waiting: its page list, then its first pages.
  void _warmNext() {
    final next = _around.next;
    if (next == null || next.locked) return;
    _nextWarmed = true;
    final at = (
      sourceId: widget.sourceId,
      seriesKey: widget.seriesKey,
      chapterKey: next.key,
    );
    final container = ProviderScope.containerOf(context, listen: false);
    warmChapter(container, at);
    // Then its first pages, once the list is here.
    container
        .read(chapterPagesProvider(at).future)
        .then((pages) => warmPages(pages.take(_warmCount)), onError: (_) {});
  }

  /// At the end of the newest chapter that can be read, the title leaves
  /// Reading and waits in Bookmarks for new chapters.
  Future<void> _checkCaughtUp() async {
    bool more(ChapterInfo? next) => next != null && !next.locked;
    final id = _titleId;
    if (id == null || more(_around.next)) return;
    // The saved list may be older than the newest chapter, so the site has
    // the last word. When it cannot be reached the saved list stands; the
    // check for new chapters brings the title back if there was one.
    final site = await ref
        .read(chaptersProvider(_title).future)
        .then<List<ChapterInfo>?>((c) => c)
        .catchError((_) => null);
    if (_wentOn) return;
    if (site != null && more(neighboursOf(site, widget.chapterKey).next)) {
      return;
    }
    final moved = await _library.caughtUp(id).catchError((_) => false);
    if (moved && mounted) setState(() => _movedToBookmarks = true);
  }

  void _save() {
    _saveTimer?.cancel();
    _saveTimer = null;
    final unsaved = _unsaved;
    final chapter = _chapter;
    if (unsaved == null || chapter == null) return;
    _unsaved = null;
    _reading
        .savePosition(
          sourceId: widget.sourceId,
          seriesKey: widget.seriesKey,
          chapter: chapter,
          pageIndex: unsaved.page,
          pageOffset: unsaved.offset,
          pageCount: _pageCount,
        )
        // The last save can race the app shutting its database; losing that
        // one write is better than crashing on the way out.
        .catchError((_) {});
  }

  // --- navigation ----------------------------------------------------------

  void _open(ChapterInfo chapter) {
    _wentOn = true;
    _save();
    context.pushReplacement(
      readerPath(widget.sourceId, widget.seriesKey, chapter.key),
    );
  }

  /// Out of the reader and the title page, to the Library tab.
  void _toLibrary() {
    _save();
    context.go('/library');
  }

  /// Every chapter of the title, to jump to any of them.
  Future<void> _showChapters() async {
    final current = _chapter;
    if (current == null) return;
    final picked = await showModalBottomSheet<ChapterInfo>(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          _ChapterSheet(title: _title, chapters: _chapters, current: current),
    );
    if (picked != null && mounted && picked.key != current.key) _open(picked);
  }

  Future<void> _verify(ChallengeRequired challenge, VoidCallback retry) async {
    final name =
        ref.read(sourceRegistryProvider).byId(widget.sourceId)?.info.name ??
        widget.sourceId;
    await context.push(
      '/verify',
      extra: (url: challenge.url, sourceName: name),
    );
    retry();
  }

  Future<void> _complete() async {
    final id = _titleId;
    if (id == null) return;
    await _library.setStatus(id, ReadingStatus.completed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Marked as completed. It is in Archive now'),
      ),
    );
    context.pop();
  }

  // --- build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // The site's chapter list is asked for once the pages are here, so it
    // never holds them up.
    final pagesReady =
        _chapter != null &&
        !ref.watch(chapterPagesProvider(_chapterRef)).isLoading;
    var siteAnswered = false;
    if (pagesReady) {
      final site = ref.watch(chaptersProvider(_title));
      // A saved list can end too early, so the site answers (or fails) first.
      siteAnswered = !site.isLoading;
      final list = site.value;
      // The site's own list replaces the saved one once it is here.
      if (!site.isLoading &&
          !site.hasError &&
          list != null &&
          !identical(list, _chapters) &&
          list.any((c) => c.key == widget.chapterKey)) {
        _chapters = list;
        _around = neighboursOf(list, widget.chapterKey);
      }
    }
    final kind = shelfFor(ref, widget.sourceId, _details?.type);
    final mode = ref.watch(settingsProvider).readerModeFor(kind);
    final chapter = _chapter;
    final newest = newestOpenOf(_chapters);
    final atNewest =
        siteAnswered && chapter != null && newest?.key == chapter.key;

    Widget body;
    if (_setupError != null) {
      body = _Failure(
        error: _setupError!,
        onRetry: () {
          askChaptersAgain(ref, _title);
          _setUp();
        },
        onVerify: _verify,
      );
    } else if (chapter == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final pages = ref.watch(chapterPagesProvider(_chapterRef));
      body = pages.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _Failure(
          error: error,
          onRetry: () => ref.invalidate(chapterPagesProvider(_chapterRef)),
          onVerify: _verify,
        ),
        data: (list) {
          _pageCount = list.length;
          if (!_warmed) {
            _warmed = true;
            warmPages(list.skip(_page).take(_warmCount));
          }
          final end = _EndCard(
            chapter: chapter,
            next: _around.next,
            onNext: _open,
            onComplete: _complete,
            onBack: () => context.pop(),
            movedToBookmarks: _movedToBookmarks,
          );
          final start = _page.clamp(0, list.length - 1);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _controls = !_controls),
            // Each mode is its own widget, so switching starts the other one
            // on the page the user is at.
            child: mode == ReaderMode.vertical
                ? _VerticalPages(
                    key: const ValueKey('vertical'),
                    pages: list,
                    end: end,
                    startPage: start,
                    startOffset: _offset,
                    onMoved: _moved,
                  )
                : _PagedPages(
                    key: const ValueKey('paged'),
                    pages: list,
                    end: end,
                    startPage: start,
                    onMoved: _moved,
                    // Manga is read right to left.
                    rightToLeft: kind == ComicKind.manga,
                  ),
          );
        },
      );
    }

    return Scaffold(
      // The reader is dark in both themes, like a page in a dark room.
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: body),
          _Bar(
            visible: _controls || chapter == null || _setupError != null,
            top: true,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        chapter?.numberText ?? 'Chapter',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      if (_details != null)
                        Text(
                          _details!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.white70),
                        ),
                    ],
                  ),
                ),
                if (_details != null && chapter != null)
                  IconButton(
                    tooltip: 'Read on another site',
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: () => showOtherSites(
                      context,
                      title: _title,
                      details: _details!,
                      chapterNumber: chapter.number,
                    ),
                  ),
                IconButton(
                  tooltip: mode == ReaderMode.vertical
                      ? 'Switch to pages'
                      : 'Switch to scrolling',
                  icon: Icon(
                    mode == ReaderMode.vertical
                        ? Icons.auto_stories_outlined
                        : Icons.swap_vert,
                  ),
                  onPressed: () => ref
                      .read(settingsProvider.notifier)
                      .setReaderMode(
                        mode == ReaderMode.vertical
                            ? ReaderMode.paged
                            : ReaderMode.vertical,
                        kind: kind,
                      ),
                ),
              ],
            ),
          ),
          if (chapter != null && _setupError == null)
            _Bar(
              visible: _controls,
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: _BarButton(
                      tooltip: 'Previous chapter',
                      icon: Icons.skip_previous,
                      label: 'Previous',
                      onPressed:
                          _around.previous == null || _around.previous!.locked
                          ? null
                          : () => _open(_around.previous!),
                    ),
                  ),
                  Expanded(
                    child: _BarButton(
                      tooltip: 'Chapters',
                      icon: Icons.format_list_numbered,
                      label: 'Chapters',
                      // This chapter and the newest one. Equal at the end,
                      // which is why Next has turned into Library.
                      detail: newest == null
                          ? null
                          : '${_short(chapter)} - ${_short(newest)}',
                      onPressed: _showChapters,
                    ),
                  ),
                  Expanded(
                    child: atNewest
                        ? _BarButton(
                            tooltip: 'Back to Library',
                            icon: Icons.collections_bookmark_outlined,
                            label: 'Library',
                            iconLast: true,
                            onPressed: _toLibrary,
                          )
                        : _BarButton(
                            tooltip: 'Next chapter',
                            icon: Icons.skip_next,
                            label: 'Next',
                            iconLast: true,
                            onPressed:
                                _around.next == null || _around.next!.locked
                                ? null
                                : () => _open(_around.next!),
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

/// A chapter as briefly as possible: its number, or the source's own label
/// when it has none.
String _short(ChapterInfo chapter) => chapter.number == null
    ? chapter.numberText
    : formatChapterNumber(chapter.number!);

/// A translucent bar over the page, at the top or bottom edge.
class _Bar extends StatelessWidget {
  const _Bar({required this.visible, required this.top, required this.child});

  final bool visible;
  final bool top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: Material(
            color: Colors.black.withValues(alpha: 0.82),
            child: SafeArea(
              top: top,
              bottom: !top,
              child: IconTheme(
                data: const IconThemeData(color: Colors.white),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A wide button in the reader's bottom bar, within reach of the thumb.
class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.detail,
    this.iconLast = false,
  });

  final String tooltip;
  final IconData icon;
  final String label;

  /// A smaller second line.
  final String? detail;

  /// Puts the icon after the label.
  final bool iconLast;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = onPressed == null ? Colors.white38 : Colors.white;
    final mark = Icon(icon, color: color, size: 24);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(Radii.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!iconLast) ...[mark, const SizedBox(width: Gap.xs + 2)],
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(color: color),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: Colors.white70),
                      ),
                  ],
                ),
              ),
              if (iconLast) ...[const SizedBox(width: Gap.xs + 2), mark],
            ],
          ),
        ),
      ),
    );
  }
}

/// One long strip: the pages one under another, then the end card.
class _VerticalPages extends StatefulWidget {
  const _VerticalPages({
    super.key,
    required this.pages,
    required this.end,
    required this.startPage,
    required this.startOffset,
    required this.onMoved,
  });

  final List<PageImage> pages;
  final Widget end;
  final int startPage;
  final double startOffset;
  final void Function(int page, double offset, {required bool atEnd}) onMoved;

  @override
  State<_VerticalPages> createState() => _VerticalPagesState();
}

class _VerticalPagesState extends State<_VerticalPages> {
  final _positions = ItemPositionsListener.create();

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_report);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_report);
    super.dispose();
  }

  void _report() {
    final visible = _positions.itemPositions.value;
    if (visible.isEmpty) return;
    // The page under the top edge of the screen is the current one.
    final onScreen = visible.where((p) => p.itemTrailingEdge > 0).toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    if (onScreen.isEmpty) return;
    final top = onScreen.first;
    final height = top.itemTrailingEdge - top.itemLeadingEdge;
    final offset = height <= 0
        ? 0.0
        : (-top.itemLeadingEdge / height).clamp(0.0, 1.0);
    final last = widget.pages.length;
    final atEnd = visible.any((p) => p.index == last);
    widget.onMoved(
      top.index.clamp(0, last - 1),
      top.index >= last ? 1.0 : offset,
      atEnd: atEnd,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // To resume part-way down a page its height must be known before it
        // loads, which it is when the source states the image size.
        final page = widget.pages[widget.startPage];
        var alignment = 0.0;
        if (page.width != null && page.height != null && page.width! > 0) {
          final height = box.maxWidth * page.height! / page.width!;
          alignment = -(widget.startOffset * height) / box.maxHeight;
        }
        return ScrollablePositionedList.builder(
          itemCount: widget.pages.length + 1,
          initialScrollIndex: widget.startPage,
          initialAlignment: alignment,
          itemPositionsListener: _positions,
          // Pages are fetched before they scroll into view.
          minCacheExtent: box.maxHeight * 2,
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) => index == widget.pages.length
              ? widget.end
              : _PageView(page: widget.pages[index], number: index + 1),
        );
      },
    );
  }
}

/// One page per screen, swiped sideways. The end card is the last screen.
class _PagedPages extends StatefulWidget {
  const _PagedPages({
    super.key,
    required this.pages,
    required this.end,
    required this.startPage,
    required this.onMoved,
    this.rightToLeft = false,
  });

  final List<PageImage> pages;
  final Widget end;
  final int startPage;
  final void Function(int page, double offset, {required bool atEnd}) onMoved;

  /// Pages turn from right to left, as manga is read.
  final bool rightToLeft;

  @override
  State<_PagedPages> createState() => _PagedPagesState();
}

class _PagedPagesState extends State<_PagedPages> {
  late final _controller = PageController(initialPage: widget.startPage);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = widget.pages.length;
    return PageView.builder(
      controller: _controller,
      reverse: widget.rightToLeft,
      itemCount: last + 1,
      // The next page is fetched while the current one is read.
      allowImplicitScrolling: true,
      onPageChanged: (index) => widget.onMoved(
        index.clamp(0, last - 1),
        index >= last ? 1.0 : 0.0,
        atEnd: index >= last,
      ),
      itemBuilder: (context, index) {
        if (index == last) return Center(child: widget.end);
        final page = widget.pages[index];
        final tall =
            page.width != null &&
            page.height != null &&
            page.height! > page.width! * 2.5;
        // A long strip cannot fit a screen; it scrolls inside its page.
        return tall
            ? SingleChildScrollView(
                child: _PageView(page: page, number: index + 1),
              )
            : InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: _PageView(page: page, number: index + 1),
                ),
              );
      },
    );
  }
}

/// One page image at full width, with a spinner while it loads and a retry
/// button if it fails.
class _PageView extends StatefulWidget {
  const _PageView({required this.page, required this.number});

  final PageImage page;
  final int number;

  @override
  State<_PageView> createState() => _PageViewState();
}

class _PageViewState extends State<_PageView> {
  int _attempt = 0;
  final _asked = traceOn ? (Stopwatch()..start()) : null;
  bool _traced = false;

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final sized = page.width != null && page.height != null && page.height! > 0;

    Widget waiting(Widget child) =>
        sized ? child : SizedBox(height: 420, child: Center(child: child));

    // A page wider than the screen is decoded at screen width: it looks the
    // same and takes less memory. Pages of unknown width are left as they are,
    // so a narrow one is never scaled up.
    final screen =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();
    final decodeWidth = page.width != null && page.width! > screen
        ? screen
        : null;

    final image = CachedNetworkImage(
      key: ValueKey(_attempt),
      imageUrl: page.url,
      httpHeaders: page.headers,
      cacheManager: pageCache,
      memCacheWidth: decodeWidth,
      width: double.infinity,
      fit: BoxFit.fitWidth,
      fadeInDuration: const Duration(milliseconds: 120),
      imageBuilder: traceOn
          ? (context, provider) {
              if (!_traced) {
                _traced = true;
                trace(
                  'page ${widget.number} shown ${_asked!.elapsedMilliseconds}ms '
                  '${page.width}x${page.height}',
                );
              }
              return Image(
                image: provider,
                width: double.infinity,
                fit: BoxFit.fitWidth,
              );
            }
          : null,
      placeholder: (_, _) => waiting(
        const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (_, _, _) => waiting(
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Page ${widget.number} did not load',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: Gap.s),
              OutlinedButton(
                onPressed: () async {
                  await CachedNetworkImage.evictFromCache(
                    page.url,
                    cacheManager: pageCache,
                  );
                  if (mounted) setState(() => _attempt++);
                },
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      label: 'Page ${widget.number}',
      child: sized
          ? AspectRatio(aspectRatio: page.width! / page.height!, child: image)
          : image,
    );
  }
}

/// Shown after the last page: on to the next chapter, or done.
class _EndCard extends StatelessWidget {
  const _EndCard({
    required this.chapter,
    required this.next,
    required this.onNext,
    required this.onComplete,
    required this.onBack,
    this.movedToBookmarks = false,
  });

  final bool movedToBookmarks;
  final ChapterInfo chapter;
  final ChapterInfo? next;
  final void Function(ChapterInfo) onNext;
  final VoidCallback onComplete;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final next = this.next;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xl, 48, Gap.xl, 96),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'End of ${chapter.numberText}',
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: Gap.s),
          Text(
            next == null
                ? 'You are caught up. This is the newest chapter here.'
                : next.locked
                ? '${next.numberText} is locked on this source.'
                : 'Next: ${next.numberText}',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: Colors.white70),
          ),
          if (movedToBookmarks) ...[
            const SizedBox(height: Gap.xs),
            Text(
              'Moved to Bookmarks, where it waits for new chapters.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
          const SizedBox(height: Gap.xl),
          if (next != null && !next.locked)
            FilledButton(
              onPressed: () => onNext(next),
              child: const Text('Next chapter'),
            )
          else ...[
            FilledButton.tonalIcon(
              onPressed: onComplete,
              icon: const Icon(Icons.check),
              label: const Text('Mark as completed'),
            ),
            const SizedBox(height: Gap.s),
            TextButton(
              onPressed: onBack,
              child: const Text('Back to the title'),
            ),
          ],
        ],
      ),
    );
  }
}

/// The title's chapters over the reader, scrolled to the one being read.
class _ChapterSheet extends ConsumerWidget {
  const _ChapterSheet({
    required this.title,
    required this.chapters,
    required this.current,
  });

  final TitleRef title;
  final List<ChapterInfo> chapters;
  final ChapterInfo current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readKeys =
        ref.watch(readKeysProvider(title)).value ?? const <String>{};
    final index = chapters.indexWhere((c) => c.key == current.key);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.s),
            child: Text(
              '${chapters.length} chapters',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: ScrollablePositionedList.builder(
              itemCount: chapters.length,
              // The current chapter shows a little below the top.
              initialScrollIndex: index < 0 ? 0 : index,
              initialAlignment: index > 2 ? 0.3 : 0,
              padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.xl),
              itemBuilder: (context, i) {
                final chapter = chapters[i];
                return ChapterRow(
                  key: ValueKey(chapter.key),
                  chapter: chapter,
                  read: readKeys.contains(readKeyOf(chapter)),
                  current: chapter.key == current.key,
                  onTap: () => Navigator.of(context).pop(chapter),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Why the chapter cannot be shown, and the way forward.
class _Failure extends StatelessWidget {
  const _Failure({
    required this.error,
    required this.onRetry,
    required this.onVerify,
  });

  final Object error;
  final VoidCallback onRetry;
  final void Function(ChallengeRequired, VoidCallback retry) onVerify;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final text = Theme.of(context).textTheme;
    final (title, message) = switch (error) {
      ChapterLocked() => (
        'This chapter is locked',
        'It is paid, in early access, or kept for the site\'s own reader, '
            'so shelp does not open it.',
      ),
      _ => (describeFailure(error).title, describeFailure(error).message),
    };
    return RetryOnResume(
      error: error,
      onRetry: onRetry,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(Gap.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: Gap.s),
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: Gap.xl),
              if (error is ChallengeRequired)
                FilledButton(
                  onPressed: () => onVerify(error, onRetry),
                  child: const Text('Open verification'),
                )
              else if (error is! ChapterLocked)
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
