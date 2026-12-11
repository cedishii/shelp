import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Sources,
    Titles,
    TitleAliases,
    SourceEntries,
    Chapters,
    LibraryEntries,
    Progress,
    ChapterReads,
    LinkRejections,
    CatalogCache,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Pass an executor in tests; the app uses the on-device file.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'shelp'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(libraryEntries, libraryEntries.newChapterAt);
        await m.addColumn(libraryEntries, libraryEntries.waitsForChapter);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
