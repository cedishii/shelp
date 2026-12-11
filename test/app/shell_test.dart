import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shelp/app/app.dart';
import 'package:shelp/app/settings/settings_controller.dart';
import 'package:shelp/app/theme/tokens.dart';
import 'package:shelp/data/db/database.dart';
import 'package:shelp/sources/api/registry.dart';

import '../sources/registry_test.dart' show FakeSource;

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Map<String, Object> stored = const {},
  SourceRegistry? registry,
  AppDatabase? db,
}) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        sourceRegistryProvider.overrideWithValue(
          registry ?? SourceRegistry([]),
        ),
        databaseProvider.overrideWith((ref) {
          // A test that brings its own database closes it too.
          if (db != null) return db;
          // Streams close at once, so no timer outlives the test.
          final own = AppDatabase(
            DatabaseConnection(
              NativeDatabase.memory(),
              closeStreamsSynchronously: true,
            ),
          );
          ref.onDispose(own.close);
          return own;
        }),
      ],
      child: const ShelpApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

ShelpColors colorsOf(WidgetTester tester) =>
    ShelpColors.of(tester.element(find.byType(Scaffold).first));

void main() {
  testWidgets('opens on Discover and switches between the four tabs', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Nothing to discover yet'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in progress'), findsOneWidget);

    await tester.tap(find.text('On hold'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing on hold'), findsOneWidget);

    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('No bookmarks yet'), findsOneWidget);

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing finished yet'), findsOneWidget);
  });

  testWidgets('a tab keeps its state while another tab is open', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dropped'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing dropped'), findsOneWidget);
  });

  testWidgets('dark is the default theme; light can be chosen and is saved', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);
    expect(colorsOf(tester).bg, ShelpColors.dark.bg);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(colorsOf(tester).bg, ShelpColors.light.bg);
    expect(prefs.getString('theme_mode'), 'light');
  });

  testWidgets('a saved text size is applied on top of the system size', (
    tester,
  ) async {
    await pumpApp(tester, stored: {'text_scale': 1.3});
    final context = tester.element(find.text('Nothing to discover yet'));
    expect(MediaQuery.textScalerOf(context).scale(10), closeTo(13, 0.001));
  });

  testWidgets('nothing overflows at the largest text size on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(tester, stored: {'text_scale': 1.3});
    for (final tab in ['Library', 'Bookmarks', 'Archive', 'Discover']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the source picker searches and selects sources', (tester) async {
    final registry = SourceRegistry([
      FakeSource('alpha', 'Alpha Scans'),
      FakeSource('beta', 'Beta Comics'),
      FakeSource('gamma', 'Gamma Toons'),
    ]);
    await pumpApp(tester, registry: registry);

    await tester.tap(find.text('All sources'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha Scans'), findsOneWidget);
    expect(find.text('Gamma Toons'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'beta');
    await tester.pumpAndSettle();
    expect(find.text('Alpha Scans'), findsNothing);
    expect(find.text('Beta Comics'), findsOneWidget);

    await tester.tap(find.text('Beta Comics'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await tester.pumpAndSettle();
    expect(find.text('Beta Comics'), findsOneWidget); // now the button label
  });

  testWidgets('the source picker says so when no source is installed', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('All sources'));
    await tester.pumpAndSettle();
    expect(find.text('No sources are installed yet.'), findsOneWidget);
  });

  testWidgets('a source can be switched off and on again in Settings', (
    tester,
  ) async {
    final registry = SourceRegistry([
      FakeSource('alpha', 'Alpha Scans'),
      FakeSource('beta', 'Beta Comics'),
    ]);
    final prefs = await pumpApp(tester, registry: registry);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sources'), 200);
    await tester.ensureVisible(find.text('Sources'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    expect(find.text('alpha.test'), findsOneWidget);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Beta Comics'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('hidden_sources'), ['beta']);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('All sources'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha Scans'), findsOneWidget);
    expect(find.text('Beta Comics'), findsNothing);
  });

  testWidgets('a source switched off earlier stays out of Discover', (
    tester,
  ) async {
    await pumpApp(
      tester,
      stored: {
        'hidden_sources': ['alpha'],
      },
      registry: SourceRegistry([FakeSource('alpha', 'Alpha Scans')]),
    );
    expect(find.text('Nothing to discover yet'), findsOneWidget);
  });
}
