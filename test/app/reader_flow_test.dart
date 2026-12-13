import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/data/repos/library_repo.dart';
import 'package:shelp/data/repos/reading_repo.dart';
import 'package:shelp/data/repos/saved_listings.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/registry.dart';

import '../sources/registry_test.dart' show FakeSource;
import 'shell_test.dart' show pumpApp;

const _series = [
  SeriesSummary(
    key: 'ashen-crown',
    name: 'Ashen Crown',
    url: 'https://alpha.test/ashen-crown',
  ),
];

const _details = SeriesDetails(
  key: 'ashen-crown',
  name: 'Ashen Crown',
  url: 'https://alpha.test/ashen-crown',
);

const _chapters = [
  ChapterInfo(key: '3', numberText: 'Chapter 3', number: 3, locked: true),
  ChapterInfo(key: '2', numberText: 'Chapter 2', number: 2),
  ChapterInfo(key: '1', numberText: 'Chapter 1', number: 1),
];

// Sized pages, so the reader can lay them out before any image arrives.
const _pages = [
  PageImage(url: 'https://img.test/1.webp', width: 800, height: 1200),
  PageImage(url: 'https://img.test/2.webp', width: 800, height: 1200),
  PageImage(url: 'https://img.test/3.webp', width: 800, height: 1200),
];

FakeSource _source() => FakeSource(
  'alpha',
  'Alpha Scans',
  series: _series,
  chapterList: _chapters,
  pageList: _pages,
);

/// Lets the reader work. Its page spinners never stop in tests, where no
/// image arrives, so time is stepped by hand instead of waiting for stillness.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The number of the page under the top of the screen, in the middle.
int? _pageAtTop(WidgetTester tester) {
  final pages = find.byWidgetPredicate(
    (w) => w is Semantics && (w.properties.label ?? '').startsWith('Page '),
  );
  for (final page in pages.evaluate()) {
    final box = page.renderObject! as RenderBox;
    final area = box.localToGlobal(Offset.zero) & box.size;
    if (area.contains(const Offset(400, 5))) {
      final label = (page.widget as Semantics).properties.label!;
      return int.parse(label.substring('Page '.length));
    }
  }
  return null;
}

Future<void> _openTitle(WidgetTester tester) async {
  await tester.tap(find.text('Ashen Crown').first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Start reading opens the first chapter and adds the title to Reading',
    (tester) async {
      await pumpApp(tester, registry: SourceRegistry([_source()]));
      await _openTitle(tester);

      await tester.tap(find.text('Start reading'));
      await _wait(tester);
      expect(find.text('Chapter 1'), findsOneWidget);
      expect(_pageAtTop(tester), 1);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(OutlinedButton, 'Reading'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('Ashen Crown'), findsOneWidget);
      expect(find.text('Recently viewed'), findsOneWidget);
    },
  );

  testWidgets('the place is saved while reading and offered again', (
    tester,
  ) async {
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.tap(find.text('Start reading'));
    await _wait(tester);

    // Each page is 800 wide and 1200 tall on an 800 by 600 screen.
    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -1500),
    );
    await _wait(tester);
    expect(_pageAtTop(tester), 2);
    // Saved after a second, without leaving the reader.
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Continue Chapter 1'), findsOneWidget);

    await tester.tap(find.text('Continue Chapter 1'));
    await _wait(tester);
    expect(_pageAtTop(tester), 2);
  });

  testWidgets('finishing a chapter marks it read and leads to the next', (
    tester,
  ) async {
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.tap(find.text('Start reading'));
    await _wait(tester);

    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -5000),
    );
    await _wait(tester);
    expect(find.text('End of Chapter 1'), findsOneWidget);

    await tester.tap(find.text('Next chapter'));
    await _wait(tester);
    expect(find.text('Chapter 2'), findsOneWidget);
    expect(_pageAtTop(tester), 1);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Chapter 1'), 200);
    expect(find.byIcon(Icons.check), findsWidgets);
  });

  testWidgets('the last free chapter offers Mark as completed', (tester) async {
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.scrollUntilVisible(find.text('Chapter 2'), 200);
    await tester.tap(find.text('Chapter 2'));
    await _wait(tester);

    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -5000),
    );
    await _wait(tester);
    expect(find.text('Chapter 3 is locked on this source.'), findsOneWidget);
    expect(find.text('Next chapter'), findsNothing);

    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Completed'), findsOneWidget);
    // Finished, so it waits in Archive only, not in Bookmarks too.
    expect(find.byTooltip('Bookmark'), findsOneWidget);
  });

  testWidgets('reaching the newest chapter moves the title to Bookmarks', (
    tester,
  ) async {
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.scrollUntilVisible(find.text('Chapter 2'), 200);
    await tester.tap(find.text('Chapter 2'));
    await _wait(tester);

    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -5000),
    );
    await _wait(tester);
    expect(
      find.text('Moved to Bookmarks, where it waits for new chapters.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Back to the title'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Reading'), findsNothing);
  });

  testWidgets('a new chapter brings a title back, and Continue opens it', (
    tester,
  ) async {
    final source = _source();
    await pumpApp(tester, registry: SourceRegistry([source]));
    await _openTitle(tester);
    await tester.scrollUntilVisible(find.text('Chapter 2'), 200);
    await tester.tap(find.text('Chapter 2'));
    await _wait(tester);
    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -5000),
    );
    await _wait(tester);
    await tester.tap(find.text('Back to the title'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Chapter 3 leaves early access.
    source.chapterList = const [
      ChapterInfo(key: '3', numberText: 'Chapter 3', number: 3),
      ChapterInfo(key: '2', numberText: 'Chapter 2', number: 2),
      ChapterInfo(key: '1', numberText: 'Chapter 1', number: 1),
    ];
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    await tester.fling(find.text('Ashen Crown'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(
      find.text('1 title has a new chapter. It is in Reading.'),
      findsOneWidget,
    );
    expect(find.text('No bookmarks yet'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('New chapter'), findsOneWidget);
    await tester.tap(find.text('Ashen Crown'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue Chapter 3'));
    await _wait(tester);
    expect(_pageAtTop(tester), 1);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('New chapter'), findsNothing);
    expect(find.text('Recently viewed'), findsOneWidget);
  });

  testWidgets('the chapter list in the reader jumps to another chapter', (
    tester,
  ) async {
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.tap(find.text('Start reading'));
    await _wait(tester);
    expect(_pageAtTop(tester), 1);

    await tester.tap(find.byTooltip('Chapters'));
    await _wait(tester);
    expect(find.text('3 chapters'), findsOneWidget);

    await tester.tap(find.text('Chapter 2').last);
    await _wait(tester);
    expect(find.text('3 chapters'), findsNothing);
    expect(find.text('Chapter 2'), findsOneWidget);
    expect(_pageAtTop(tester), 1);
  });

  testWidgets('a locked chapter is not opened', (tester) async {
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.scrollUntilVisible(find.text('Chapter 3'), 200);
    await tester.tap(find.text('Chapter 3'));
    await tester.pumpAndSettle();
    expect(find.text('This chapter is locked on the source.'), findsOneWidget);
    expect(find.byTooltip('Next chapter'), findsNothing);
  });

  testWidgets(
    'the reader switches between scrolling and pages, and remembers',
    (tester) async {
      final prefs = await pumpApp(
        tester,
        registry: SourceRegistry([_source()]),
      );
      await _openTitle(tester);
      await tester.tap(find.text('Start reading'));
      await _wait(tester);

      await tester.tap(find.byTooltip('Switch to pages'));
      await _wait(tester);
      expect(prefs.getString('reader_mode'), 'paged');
      expect(find.byType(PageView), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-600, 0));
      await _wait(tester);
      expect(_pageAtTop(tester), 2);
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('a chapter can be moved to another site and the place follows', (
    tester,
  ) async {
    final beta = FakeSource(
      'beta',
      'Beta Comics',
      series: const [
        SeriesSummary(
          key: 'ashen-crown-b',
          name: 'Ashen Crown (Beta)',
          url: 'https://beta.test/ashen-crown-b',
        ),
      ],
      chapterList: const [
        ChapterInfo(key: '4', numberText: 'Chapter 4', number: 4),
        ..._chapters,
      ],
      pageList: _pages,
    );
    await pumpApp(tester, registry: SourceRegistry([_source(), beta]));
    await _openTitle(tester);
    await tester.tap(find.text('Start reading'));
    await _wait(tester);
    expect(_pageAtTop(tester), 1);

    await tester.tap(find.byTooltip('Read on another site'));
    await _wait(tester);
    await tester.tap(find.text('Ashen Crown (Beta)'));
    await _wait(tester);

    // The same chapter, now from the other site.
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(_pageAtTop(tester), 1);
    // Only the other site has chapter 4.
    expect(find.text('1 - 4'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));

    // Back on the first site's page, the place read elsewhere is offered.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Continue Chapter 1'), findsOneWidget);
  });

  testWidgets('the bottom bar moves between chapters', (tester) async {
    // A narrow phone, where the three buttons have the least room.
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    final modes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
          modes.add(call.arguments);
        }
        return null;
      },
    );
    await tester.tap(find.text('Start reading'));
    await _wait(tester);

    expect(find.text('1 - 2'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await _wait(tester);
    expect(find.text('Chapter 2'), findsOneWidget);
    // Still full screen after the first chapter has closed.
    expect(modes.last, 'SystemUiMode.immersiveSticky');
    await tester.tap(find.text('Previous'));
    await _wait(tester);
    expect(find.text('Chapter 1'), findsOneWidget);

    // The chapter list is down here too, within reach of the thumb.
    expect(tester.getCenter(find.text('Chapters')).dy, greaterThan(700));
    await tester.tap(find.text('Chapters'));
    await _wait(tester);
    expect(find.text('3 chapters'), findsOneWidget);
  });

  testWidgets('on the newest chapter Next becomes Library', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, registry: SourceRegistry([_source()]));
    await _openTitle(tester);
    await tester.tap(find.text('Start reading'));
    await _wait(tester);
    expect(find.text('Library'), findsNothing);
    await tester.tap(find.text('Next'));
    await _wait(tester);

    // Chapter 3 is locked, so 2 is the newest that can be read.
    expect(find.text('2 - 2'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    // Left before the end, so it is still in Reading.
    expect(find.text('Ashen Crown'), findsOneWidget);
  });

  group('while the site has not answered', () {
    late AppDatabase db;
    setUp(
      () => db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      ),
    );
    tearDown(() => db.close());

    /// Stopped in chapter 1 on an earlier day.
    Future<void> stoppedInChapter1() async {
      await LibraryRepo(db).ensureTitle('alpha', 'Alpha Scans', _details);
      final reading = ReadingRepo(db);
      await reading.startReading('alpha', 'ashen-crown');
      await reading.savePosition(
        sourceId: 'alpha',
        seriesKey: 'ashen-crown',
        chapter: _chapters.last,
        pageIndex: 1,
        pageOffset: 0,
        pageCount: 3,
      );
    }

    Future<void> saveCopies(List<ChapterInfo> chapters) async {
      // From days ago, so the site is asked again.
      final saved = SavedListings(
        db,
        clock: () => DateTime.now().subtract(const Duration(days: 2)),
      );
      await saved.saveDetails('alpha', 'ashen-crown', _details);
      await saved.saveChapters('alpha', 'ashen-crown', chapters);
    }

    Future<void> openFromLibrary(WidgetTester tester) async {
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ashen Crown').first);
      await _wait(tester);
    }

    testWidgets('Continue is there from the saved place alone', (tester) async {
      await stoppedInChapter1();
      final source = _source()..gate = Completer();
      await pumpApp(tester, registry: SourceRegistry([source]), db: db);
      await openFromLibrary(tester);
      expect(find.text('Continue Chapter 1'), findsOneWidget);

      source.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Continue Chapter 1'), findsOneWidget);
      expect(find.text('3 chapters'), findsOneWidget);
    });

    testWidgets('the saved list shows and a chapter opens from it', (
      tester,
    ) async {
      await stoppedInChapter1();
      await saveCopies(_chapters);
      final source = _source()..gate = Completer();
      await pumpApp(tester, registry: SourceRegistry([source]), db: db);
      await openFromLibrary(tester);
      expect(find.text('3 chapters'), findsOneWidget);
      expect(find.text('Checking for new chapters'), findsOneWidget);

      await tester.tap(find.text('Continue Chapter 1'));
      await _wait(tester);
      expect(_pageAtTop(tester), 2);
      source.gate!.complete();
      await _wait(tester);
    });

    testWidgets('an old saved list does not count as caught up', (
      tester,
    ) async {
      await stoppedInChapter1();
      await saveCopies([_chapters.last]);
      final source = _source()..gate = Completer();
      await pumpApp(tester, registry: SourceRegistry([source]), db: db);
      await openFromLibrary(tester);
      await tester.tap(find.text('Continue Chapter 1'));
      await _wait(tester);
      await tester.drag(
        find.byType(ScrollablePositionedList),
        const Offset(0, -5000),
      );
      await _wait(tester);
      expect(find.text('End of Chapter 1'), findsOneWidget);
      expect(find.text('Next chapter'), findsNothing);
      expect(find.text('Library'), findsNothing);

      // The site knows chapter 2.
      source.gate!.complete();
      await _wait(tester);
      expect(find.text('Next chapter'), findsOneWidget);
      expect(
        find.text('Moved to Bookmarks, where it waits for new chapters.'),
        findsNothing,
      );
    });

    testWidgets('a failing site leaves the saved copy in place', (
      tester,
    ) async {
      await stoppedInChapter1();
      await saveCopies(_chapters);
      final source = _source()..chapterFailure = const SourceOffline('alpha');
      await pumpApp(tester, registry: SourceRegistry([source]), db: db);
      await openFromLibrary(tester);
      await tester.pumpAndSettle();
      expect(find.text('Continue Chapter 1'), findsOneWidget);
      expect(find.text('Could not check for new chapters'), findsOneWidget);

      source.chapterFailure = null;
      await tester.ensureVisible(find.text('Try again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Could not check for new chapters'), findsNothing);
    });
  });
}
