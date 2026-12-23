// Times the main paths against the real sites, on a device or emulator:
//   flutter drive --profile --dart-define=SHELP_TRACE=true \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/perf_test.dart
// Timing lines start with SHELPT in the device log. Not part of the normal
// test run: it needs the network and takes minutes.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shelp/app/app.dart';
import 'package:shelp/app/router.dart';
import 'package:shelp/app/settings/settings_controller.dart';
import 'package:shelp/core/trace.dart';
import 'package:shelp/data/repos/providers.dart';
import 'package:shelp/features/reader/reader_screen.dart';
import 'package:shelp/sources/api/models.dart';

const _sources = String.fromEnvironment(
  'PERF_SOURCES',
  defaultValue: 'asura,mgeko,toonily',
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('perf', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    final clock = Stopwatch()..start();
    trace('perf start');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const ShelpApp()),
    );

    Future<bool> until(bool Function() done, {int seconds = 60}) async {
      final limit = DateTime.now().add(Duration(seconds: seconds));
      while (DateTime.now().isBefore(limit)) {
        if (done()) return true;
        await tester.pump(const Duration(milliseconds: 50));
      }
      return false;
    }

    final router = container.read(routerProvider);
    // Keeps the providers the screens use alive and readable.
    final trending = container.listen(
      sectionProvider(CatalogSection.trending),
      (_, _) {},
    );
    final latest = container.listen(
      sectionProvider(CatalogSection.latest),
      (_, _) {},
    );
    final popular = container.listen(
      sectionProvider(CatalogSection.popular),
      (_, _) {},
    );
    await until(() => (trending.read().value?.items.isNotEmpty ?? false));
    trace('perf discover first items ${clock.elapsedMilliseconds}ms');
    await until(() => trending.read().value?.loading == false, seconds: 90);
    await until(() => latest.read().value?.loading == false, seconds: 90);
    trace('perf discover all sites ${clock.elapsedMilliseconds}ms');

    for (final sourceId in _sources.split(',')) {
      final items = [
        ...?trending.read().value?.items,
        ...?latest.read().value?.items,
        ...?popular.read().value?.items,
      ].where((i) => i.sourceId == sourceId).toList();
      if (items.isEmpty) {
        trace('perf $sourceId nothing listed');
        continue;
      }
      final item = items.first;
      final title = (sourceId: sourceId, key: item.series.key);
      trace('perf $sourceId open title ${item.series.key}');
      final t0 = clock.elapsedMilliseconds;
      router.push(
        '/title/$sourceId/${Uri.encodeComponent(item.series.key)}',
        extra: item.series,
      );
      final chapters = container.listen(chaptersProvider(title), (_, _) {});
      await until(() => !chapters.read().isLoading, seconds: 90);
      trace(
        'perf $sourceId chapters ${clock.elapsedMilliseconds - t0}ms '
        '${chapters.read().hasError ? 'error ${chapters.read().error}' : '${chapters.read().value!.length}'}',
      );
      final list = chapters.read().value ?? const <ChapterInfo>[];
      final open = list.where((c) => !c.locked).toList();
      if (open.length < 2) continue;
      // An older chapter, as when reading through a series.
      final index = open.length ~/ 2;
      final chapter = open[index];
      final next = open[index - 1];
      final t1 = clock.elapsedMilliseconds;
      router.push(readerPath(sourceId, item.series.key, chapter.key));
      final pages = container.listen(
        chapterPagesProvider((
          sourceId: sourceId,
          seriesKey: item.series.key,
          chapterKey: chapter.key,
        )),
        (_, _) {},
      );
      await until(() => !pages.read().isLoading, seconds: 90);
      trace(
        'perf $sourceId pages ${clock.elapsedMilliseconds - t1}ms '
        '${pages.read().hasError ? 'error ${pages.read().error}' : '${pages.read().value!.length}'}',
      );
      // Time for the first images to arrive, then scroll down the chapter.
      await until(() => false, seconds: 12);
      for (var i = 0; i < 40; i++) {
        await tester.fling(
          find.byType(Scaffold).last,
          const Offset(0, -1500),
          9000,
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
      // Reading on for a while, as the next chapter gets ready.
      await until(() => false, seconds: 10);
      final t2 = clock.elapsedMilliseconds;
      router.pushReplacement(readerPath(sourceId, item.series.key, next.key));
      final nextPages = container.listen(
        chapterPagesProvider((
          sourceId: sourceId,
          seriesKey: item.series.key,
          chapterKey: next.key,
        )),
        (_, _) {},
      );
      await until(() => !nextPages.read().isLoading, seconds: 90);
      trace(
        'perf $sourceId next chapter pages ${clock.elapsedMilliseconds - t2}ms',
      );
      await until(() => false, seconds: 8);
      nextPages.close();
      router.pop();
      await tester.pump(const Duration(milliseconds: 500));
      router.pop();
      await tester.pump(const Duration(milliseconds: 500));
      pages.close();
      chapters.close();
    }
    // As after closing and reopening the app: everything kept in memory is
    // gone, what the database holds stays.
    final reopened = [
      for (final sourceId in _sources.split(','))
        ...[
          ...?trending.read().value?.items,
          ...?latest.read().value?.items,
          ...?popular.read().value?.items,
        ].where((i) => i.sourceId == sourceId).take(1),
    ];
    trending.close();
    latest.close();
    popular.close();
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 2));

    final again = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    final t3 = clock.elapsedMilliseconds;
    trace('perf reopen');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: again, child: const ShelpApp()),
    );
    final trending2 = again.listen(
      sectionProvider(CatalogSection.trending),
      (_, _) {},
    );
    await until(() => (trending2.read().value?.items.isNotEmpty ?? false));
    trace(
      'perf reopen discover first items ${clock.elapsedMilliseconds - t3}ms',
    );
    await until(() => false, seconds: 5);
    final router2 = again.read(routerProvider);
    for (final item in reopened) {
      final sourceId = item.sourceId;
      final key = item.series.key;
      final t4 = clock.elapsedMilliseconds;
      router2.push('/title/$sourceId/${Uri.encodeComponent(key)}');
      final position = again.listen(
        readingPositionProvider((sourceId: sourceId, key: key)),
        (_, _) {},
      );
      await until(() => position.read().value != null, seconds: 30);
      trace(
        'perf reopen $sourceId continue ready ${clock.elapsedMilliseconds - t4}ms',
      );
      final at = position.read().value;
      if (at == null) continue;
      final t5 = clock.elapsedMilliseconds;
      router2.push(readerPath(sourceId, key, at.chapterKey));
      final pages = again.listen(
        chapterPagesProvider((
          sourceId: sourceId,
          seriesKey: key,
          chapterKey: at.chapterKey,
        )),
        (_, _) {},
      );
      await until(() => !pages.read().isLoading, seconds: 90);
      trace(
        'perf reopen $sourceId continue pages ${clock.elapsedMilliseconds - t5}ms '
        '${pages.read().hasError ? 'error ${pages.read().error}' : '${pages.read().value!.length}'}',
      );
      await until(() => false, seconds: 10);
      router2.pop();
      await tester.pump(const Duration(milliseconds: 500));
      router2.pop();
      await tester.pump(const Duration(milliseconds: 500));
      pages.close();
      position.close();
    }
    trace('perf done ${clock.elapsedMilliseconds}ms');
  });
}
