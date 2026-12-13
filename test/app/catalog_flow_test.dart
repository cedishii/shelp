import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/repos/catalog_repo.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/features/search/search_screen.dart' show searchPause;
import 'package:shelp/sources/api/registry.dart';

import '../sources/registry_test.dart' show FakeSource;
import 'shell_test.dart' show pumpApp;

const _series = [
  SeriesSummary(
    key: 'ashen-crown',
    name: 'Ashen Crown',
    url: 'https://alpha.test/ashen-crown',
    alternativeNames: ['Crown of Ash'],
    author: 'Sample Author',
    chapterCount: 12,
    latestChapterNumber: 12,
  ),
  SeriesSummary(
    key: 'glasswing',
    name: 'Glasswing',
    url: 'https://alpha.test/glasswing',
  ),
];

void main() {
  testWidgets('Discover lists what the sources offer, by section', (
    tester,
  ) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );

    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Latest updates'), findsOneWidget);
    // The fake source offers no trending section, so none is shown.
    expect(find.text('Trending'), findsNothing);
    expect(find.text('Ashen Crown'), findsWidgets);
    expect(find.text('Ch. 12 · Alpha Scans'), findsWidgets);
  });

  testWidgets('a failing source shows what happened and can be retried', (
    tester,
  ) async {
    final source = FakeSource(
      'alpha',
      'Alpha Scans',
      series: _series,
      failure: const SourceOffline('alpha'),
    );
    await pumpApp(tester, registry: SourceRegistry([source]));

    expect(find.text('Could not reach the source'), findsWidgets);

    source.failure = null;
    await tester.tap(find.text('Try again').first);
    await tester.pumpAndSettle();
    expect(find.text('Ashen Crown'), findsWidgets);
  });

  testWidgets('one source failing does not hide the others', (tester) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
        FakeSource('beta', 'Beta Comics', failure: const SourceOffline('beta')),
      ]),
    );
    expect(find.text('Ashen Crown'), findsWidgets);
    expect(find.text('Could not reach the source'), findsNothing);
  });

  testWidgets('opening a title shows its details, and a bookmark is kept', (
    tester,
  ) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );

    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();

    expect(find.text('A sample description for Ashen Crown.'), findsOneWidget);
    expect(find.text('Crown of Ash'), findsOneWidget);
    expect(find.text('On Alpha Scans'), findsOneWidget);
    expect(find.text('Chapter 12'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Ashen Crown'), findsOneWidget);
    expect(find.text('No bookmarks yet'), findsNothing);
  });

  testWidgets('search finds titles in the selected sources', (tester) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Find a title'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'glass');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Glasswing'), findsOneWidget);
    expect(find.text('Ashen Crown'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
  });

  testWidgets('search shows results while typing', (tester) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'gl');
    await tester.pump(searchPause * 2);
    await tester.pumpAndSettle();
    expect(find.text('Find a title'), findsOneWidget, reason: 'too short');

    await tester.enterText(find.byType(TextField), 'glass');
    await tester.pump(searchPause);
    await tester.pumpAndSettle();
    expect(find.text('Glasswing'), findsOneWidget);
    expect(find.text('Ashen Crown'), findsNothing);
  });

  testWidgets(
    'Discover leaves out what the library holds, on every site; search does not',
    (tester) async {
      await pumpApp(
        tester,
        registry: SourceRegistry([
          FakeSource('alpha', 'Alpha Scans', series: _series),
          FakeSource(
            'beta',
            'Beta Comics',
            series: const [
              SeriesSummary(
                key: 'ashen-crown-2',
                name: 'The Ashen Crown',
                url: 'https://beta.test/ashen-crown-2',
              ),
            ],
          ),
        ]),
      );
      expect(find.text('The Ashen Crown'), findsWidgets);

      await tester.tap(find.text('Ashen Crown').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Bookmark'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Ashen Crown'), findsNothing);
      expect(find.text('The Ashen Crown'), findsNothing, reason: 'a copy');
      expect(find.text('Glasswing'), findsWidgets);

      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ashen');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Ashen Crown'), findsOneWidget);
      expect(find.text('The Ashen Crown'), findsOneWidget);
    },
  );

  testWidgets('title page fits a small phone at the largest text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(
      tester,
      stored: {'text_scale': 1.3},
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the title page lists every chapter once they load', (
    tester,
  ) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource(
          'alpha',
          'Alpha Scans',
          series: _series,
          chapterList: const [
            ChapterInfo(
              key: '3',
              numberText: 'Chapter 3',
              number: 3,
              locked: true,
            ),
            ChapterInfo(key: '2', numberText: 'Chapter 2', number: 2),
            ChapterInfo(key: '1', numberText: 'Chapter 1', number: 1),
          ],
        ),
      ]),
    );
    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();

    expect(find.text('3 chapters'), findsOneWidget);
    expect(find.text('Latest chapters'), findsNothing);
    await tester.scrollUntilVisible(find.text('Chapter 1'), 200);
    expect(find.text('Chapter 1'), findsOneWidget);
  });

  testWidgets(
    'when the source wants verification, the title page offers it and keeps the latest chapters',
    (tester) async {
      await pumpApp(
        tester,
        registry: SourceRegistry([
          FakeSource(
            'alpha',
            'Alpha Scans',
            series: _series,
            chapterFailure: const ChallengeRequired(
              'alpha',
              url: 'https://alpha.test/ashen-crown/chapter/1',
            ),
          ),
        ]),
      );
      await tester.tap(find.text('Ashen Crown').first);
      await tester.pumpAndSettle();

      expect(find.text('Latest chapters'), findsOneWidget);
      expect(find.text('Chapter 12'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Open verification'), 200);
      expect(
        find.text('Verification needed for the chapter list'),
        findsOneWidget,
      );
    },
  );

  testWidgets('another chapter list failure can be retried', (tester) async {
    final source = FakeSource(
      'alpha',
      'Alpha Scans',
      series: _series,
      chapterFailure: const SourceOffline('alpha'),
    );
    await pumpApp(tester, registry: SourceRegistry([source]));
    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Try again'), 200);
    expect(find.text('Could not load the chapter list'), findsOneWidget);

    source.chapterFailure = null;
    await tester.ensureVisible(find.text('Try again'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the chapter list'), findsNothing);
  });

  testWidgets('the search text is cleared in one tap', (tester) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Clear'), findsNothing);

    await tester.enterText(find.byType(TextField), 'ashen');
    await tester.pump();
    expect(find.byTooltip('Clear'), findsOneWidget);
    await tester.pump(searchPause);
    await tester.pumpAndSettle();
    expect(find.text('Ashen Crown'), findsWidgets);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
    expect(field.focusNode!.hasFocus, isTrue);
    expect(find.text('Find a title'), findsOneWidget);
    expect(find.byTooltip('Clear'), findsNothing);
  });

  testWidgets('a slow site does not hold up the others', (tester) async {
    final slow = FakeSource(
      'beta',
      'Beta Scans',
      series: const [
        SeriesSummary(key: 'late', name: 'Late One', url: 'https://b.test/l'),
      ],
    )..browseGate = Completer();
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
        slow,
      ]),
    );
    expect(find.text('Ashen Crown'), findsWidgets);
    expect(find.text('Late One'), findsNothing);

    slow.browseGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Late One'), findsWidgets);
  });

  testWidgets('Discover opens with the lists from last time', (tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final source = FakeSource('alpha', 'Alpha Scans', series: _series);
    await CatalogRepo(
      db,
      SourceRegistry([source]),
      clock: () => DateTime.now().subtract(const Duration(days: 3)),
    ).section('alpha', CatalogSection.latest);

    source.browseGate = Completer();
    await pumpApp(tester, registry: SourceRegistry([source]), db: db);
    expect(find.text('Ashen Crown'), findsOneWidget);
    source.browseGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a failed chapter list loads again on return to the app', (
    tester,
  ) async {
    final source = FakeSource(
      'alpha',
      'Alpha Scans',
      series: _series,
      chapterFailure: const SourceOffline.because(
        OfflineReason.addressNotFound,
        'alpha',
      ),
    );
    await pumpApp(tester, registry: SourceRegistry([source]));
    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Try again'), 200);
    expect(find.textContaining('may block the site'), findsOneWidget);

    // The phone is put away, the connection comes back, the user returns.
    source.chapterFailure = null;
    await _leaveAndReturn(tester);
    expect(find.text('Could not load the chapter list'), findsNothing);
  });

  testWidgets('a verification is not asked again by itself', (tester) async {
    final source = FakeSource(
      'alpha',
      'Alpha Scans',
      series: _series,
      chapterFailure: const ChallengeRequired('alpha', url: 'https://a.test'),
    );
    await pumpApp(tester, registry: SourceRegistry([source]));
    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();
    final calls = source.chapterCalls;
    await _leaveAndReturn(tester);
    expect(source.chapterCalls, calls);
  });

  testWidgets('a title is added to the library, moved, and sent to Archive', (
    tester,
  ) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );
    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();

    // Add to library, as Reading.
    await tester.tap(find.text('Add to library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reading'));
    await tester.pumpAndSettle();
    expect(find.text('Add to library'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Reading'), findsOneWidget);

    // Move it to On hold through the same button.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reading'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('On hold'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'On hold'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in progress'), findsOneWidget);
    await tester.tap(find.text('On hold'));
    await tester.pumpAndSettle();
    expect(find.text('Ashen Crown'), findsOneWidget);

    // Open it from the library and mark it completed.
    await tester.tap(find.text('Ashen Crown'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as completed'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Completed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Nothing on hold'), findsOneWidget);
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Ashen Crown'), findsOneWidget);
    expect(find.text('Nothing finished yet'), findsNothing);
  });

  testWidgets('a title can be removed from the library', (tester) async {
    await pumpApp(
      tester,
      registry: SourceRegistry([
        FakeSource('alpha', 'Alpha Scans', series: _series),
      ]),
    );
    await tester.tap(find.text('Ashen Crown').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Completed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from library'));
    await tester.pumpAndSettle();
    expect(find.text('Add to library'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing finished yet'), findsOneWidget);
  });
}

Future<void> _leaveAndReturn(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}
