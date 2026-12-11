import 'package:drift/drift.dart';

// Schema v2. Documented in docs/DATABASE.md; keep the two in step.

/// Reading status of a title. Bookmarked is a separate flag.
enum ReadingStatus { reading, onHold, dropped, completed }

@DataClassName('SourceRow')
class Sources extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text().withDefault(const Constant('builtin'))();
  TextColumn get engine => text().nullable()();
  TextColumn get baseUrl => text().nullable()();
  TextColumn get overrides => text().nullable()();
  TextColumn get name => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  BoolColumn get inCatalog => boolean().withDefault(const Constant(true))();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastOkAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TitleRow')
@TableIndex(name: 'titles_normalized_name', columns: {#normalizedName})
class Titles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get type => text().nullable()();
  TextColumn get pubStatus => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('TitleAliasRow')
@TableIndex(name: 'title_aliases_normalized', columns: {#normalizedAlias})
class TitleAliases extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get titleId =>
      integer().references(Titles, #id, onDelete: KeyAction.cascade)();
  TextColumn get alias => text()();
  TextColumn get normalizedAlias => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {titleId, normalizedAlias},
  ];
}

@DataClassName('SourceEntryRow')
class SourceEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get titleId => integer().references(Titles, #id)();
  TextColumn get sourceId => text().references(Sources, #id)();
  TextColumn get sourceKey => text()();
  TextColumn get url => text()();
  TextColumn get name => text()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get author => text().nullable()();
  TextColumn get artist => text().nullable()();
  TextColumn get type => text().nullable()();
  RealColumn get latestChapterNumber => real().nullable()();
  DateTimeColumn get latestChapterAt => dateTime().nullable()();

  /// `auto`, `confirmed` or `manual`.
  TextColumn get linkOrigin => text().withDefault(const Constant('auto'))();
  DateTimeColumn get detailsFetchedAt => dateTime().nullable()();
  DateTimeColumn get chaptersFetchedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceId, sourceKey},
  ];
}

@DataClassName('ChapterRow')
class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceEntryId =>
      integer().references(SourceEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceKey => text()();
  RealColumn get number => real().nullable()();
  TextColumn get numberText => text()();
  TextColumn get name => text().nullable()();
  TextColumn get volume => text().nullable()();
  TextColumn get groupName => text().nullable()();
  DateTimeColumn get uploadedAt => dateTime().nullable()();
  BoolColumn get locked => boolean().withDefault(const Constant(false))();
  IntColumn get pageCount => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceEntryId, sourceKey},
  ];
}

@DataClassName('LibraryEntryRow')
class LibraryEntries extends Table {
  IntColumn get titleId => integer().references(Titles, #id)();
  TextColumn get status => textEnum<ReadingStatus>().nullable()();
  BoolColumn get bookmarked => boolean().withDefault(const Constant(false))();
  IntColumn get preferredSourceEntryId =>
      integer().nullable().references(SourceEntries, #id)();
  BoolColumn get lockSource => boolean().withDefault(const Constant(false))();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get statusChangedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// When a new chapter brought the title back to Reading; null once the user
  /// opens a chapter or moves the title. Since v2.
  DateTimeColumn get newChapterAt => dateTime().nullable()();

  /// For a bookmarked title: true when the user had read everything and waits
  /// for more, false when it was set aside, null when not known yet. Since v2.
  BoolColumn get waitsForChapter => boolean().nullable()();

  @override
  Set<Column> get primaryKey => {titleId};
}

/// Current reading position, one row per title.
@DataClassName('ProgressRow')
class Progress extends Table {
  IntColumn get titleId => integer().references(Titles, #id)();
  IntColumn get sourceEntryId => integer().references(SourceEntries, #id)();
  IntColumn get chapterId => integer().references(Chapters, #id)();
  RealColumn get chapterNumber => real().nullable()();
  IntColumn get pageIndex => integer().withDefault(const Constant(0))();
  RealColumn get pageOffset => real().withDefault(const Constant(0))();
  RealColumn get chapterFraction => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {titleId};
}

/// Read state that carries across sources.
///
/// [readKey] is `n:<number>` when the chapter number is known, so the same
/// chapter on another source counts as read, or `c:<chapterId>` when it is not.
@DataClassName('ChapterReadRow')
class ChapterReads extends Table {
  IntColumn get titleId => integer().references(Titles, #id)();
  TextColumn get readKey => text()();
  IntColumn get chapterId => integer().nullable()();
  IntColumn get sourceEntryId => integer().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  RealColumn get lastFraction => real().withDefault(const Constant(0))();
  DateTimeColumn get firstReadAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastReadAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {titleId, readKey};
}

/// Suggested links the user declined, so they are not offered again.
@DataClassName('LinkRejectionRow')
class LinkRejections extends Table {
  IntColumn get titleId =>
      integer().references(Titles, #id, onDelete: KeyAction.cascade)();
  IntColumn get sourceEntryId =>
      integer().references(SourceEntries, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get rejectedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {titleId, sourceEntryId};
}

@DataClassName('CatalogCacheRow')
class CatalogCache extends Table {
  TextColumn get sourceId => text()();
  TextColumn get section => text()();
  IntColumn get page => integer()();
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {sourceId, section, page};
}
