import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/repos/providers.dart';
import '../features/archive/archive_screen.dart';
import '../features/bookmarks/bookmarks_screen.dart';
import '../features/discover/discover_screen.dart';
import '../features/library/library_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reader/reader_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/sources/sources_screen.dart';
import '../features/title/title_screen.dart';
import '../features/verify/verify_screen.dart';
import '../sources/api/models.dart';

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch tab(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );

  return GoRouter(
    initialLocation: '/discover',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          tab('/discover', const DiscoverScreen()),
          tab('/library', const LibraryScreen()),
          tab('/bookmarks', const BookmarksScreen()),
          tab('/archive', const ArchiveScreen()),
        ],
      ),
      GoRoute(
        path: '/title/:sourceId/:key',
        builder: (_, state) => TitleScreen(
          sourceId: state.pathParameters['sourceId']!,
          seriesKey: state.pathParameters['key']!,
          summary: state.extra is SeriesSummary
              ? state.extra! as SeriesSummary
              : null,
        ),
      ),
      GoRoute(
        path: '/read/:sourceId/:key/:chapter',
        builder: (_, state) => ReaderScreen(
          // A new reader for each chapter, so nothing carries over.
          key: ValueKey(state.uri.toString()),
          sourceId: state.pathParameters['sourceId']!,
          seriesKey: state.pathParameters['key']!,
          chapterKey: state.pathParameters['chapter']!,
        ),
      ),
      GoRoute(
        path: '/verify',
        builder: (_, state) {
          final args = state.extra! as ({String url, String sourceName});
          return VerifyScreen(url: args.url, sourceName: args.sourceName);
        },
      ),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/sources', builder: (_, _) => const SourcesScreen()),
    ],
  );
});

/// The four-tab frame. Each tab keeps its own navigation stack and state.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with SingleTickerProviderStateMixin {
  /// A short fade when the tab changes, instead of a hard cut.
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );

  late final AppLifecycleListener _lifecycle;
  Timer? _firstCheck;

  /// The Library tab's place in the bar.
  static const _library = 1;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkNewChapters);
    // The first screen goes first; this can wait a moment.
    _firstCheck = Timer(const Duration(seconds: 5), _checkNewChapters);
  }

  /// Looks for new chapters of the titles that wait in Bookmarks. Asks the
  /// sites at most once every three hours, however often this is called. A site that
  /// does not answer is left for next time without a word.
  void _checkNewChapters() {
    unawaited(
      ref
          .read(newChaptersProvider)
          .check()
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.shell.currentIndex != widget.shell.currentIndex) {
      _fade.forward(from: 0.3);
      if (widget.shell.currentIndex == _library) _checkNewChapters();
    }
  }

  @override
  void dispose() {
    _firstCheck?.cancel();
    _lifecycle.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
          child: shell,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          // Tapping the current tab returns to its first screen.
          initialLocation: index == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(Icons.collections_bookmark),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Bookmarks',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Archive',
          ),
        ],
      ),
    );
  }
}
