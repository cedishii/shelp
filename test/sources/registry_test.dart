import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/net/source_browser.dart';
import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/features/sources/source_picker.dart';
import 'package:shelp/sources/api/exceptions.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/registry.dart';
import 'package:shelp/sources/api/source.dart';

class _NoHttp implements SourceHttp {
  @override
  Future<String> getText(String sourceId, Uri url) =>
      throw StateError('no network in tests');
}

class _NoBrowser implements SourceBrowser {
  @override
  Future<String> getPage(String sourceId, Uri url, {String? waitFor}) =>
      throw StateError('no browser in tests');
}

class FakeSource implements Source {
  FakeSource(
    String id,
    String name, {
    this.series = const [],
    this.failure,
    this.chapterList = const [],
    this.chapterFailure,
    this.pageList = const [],
  }) : info = SourceInfo(
         id: id,
         name: name,
         baseUrl: 'https://$id.test',
         sections: const {CatalogSection.latest, CatalogSection.popular},
       );

  @override
  final SourceInfo info;

  /// Invented sample series this source lists.
  final List<SeriesSummary> series;

  /// When set, every listing request fails with it.
  SourceException? failure;

  /// The full chapter list every series of this source has.
  List<ChapterInfo> chapterList;

  /// When set, asking for the chapter list fails with it.
  SourceException? chapterFailure;

  /// The pages every chapter of this source has.
  final List<PageImage> pageList;

  /// While set and not completed, details and chapter lists do not answer.
  Completer<void>? gate;

  /// The same for listings.
  Completer<void>? browseGate;

  int browseCalls = 0;
  int chapterCalls = 0;

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) async {
    browseCalls++;
    await browseGate?.future;
    if (failure != null) throw failure!;
    return Paged(items: series, hasMore: false);
  }

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) async {
    if (failure != null) throw failure!;
    final q = query.toLowerCase();
    return Paged(
      items: series.where((s) => s.name.toLowerCase().contains(q)).toList(),
      hasMore: false,
    );
  }

  @override
  Future<SeriesDetails> details(String seriesKey) async {
    await gate?.future;
    final s = series.firstWhere(
      (s) => s.key == seriesKey,
      orElse: () => throw SourceNotFound(info.id, seriesKey),
    );
    return SeriesDetails(
      key: s.key,
      name: s.name,
      url: s.url,
      alternativeNames: s.alternativeNames,
      author: s.author,
      description: 'A sample description for ${s.name}.',
      genres: const ['Action', 'Fantasy'],
      chapterCount: s.chapterCount,
      previewChapters: const [
        ChapterInfo(
          key: '12',
          numberText: 'Chapter 12',
          number: 12,
          locked: true,
        ),
        ChapterInfo(key: '11', numberText: 'Chapter 11', number: 11),
      ],
    );
  }

  @override
  Future<List<ChapterInfo>> chapters(
    String seriesKey, {
    bool fresh = false,
  }) async {
    chapterCalls++;
    await gate?.future;
    if (chapterFailure != null) throw chapterFailure!;
    return chapterList;
  }

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async =>
      pageList;
}

void main() {
  test('finds sources by id and keeps their order', () {
    final registry = SourceRegistry([
      FakeSource('one', 'One'),
      FakeSource('two', 'Two'),
    ]);
    expect(registry.all.map((s) => s.info.id), ['one', 'two']);
    expect(registry.byId('two')?.info.name, 'Two');
    expect(registry.byId('nope'), isNull);
  });

  test('rejects two sources with the same id', () {
    expect(
      () => SourceRegistry([FakeSource('one', 'A'), FakeSource('one', 'B')]),
      throwsArgumentError,
    );
  });

  test('the built-in registry holds every built-in source once', () {
    final registry = SourceRegistry(builtInSources(_NoHttp(), _NoBrowser()));
    expect(registry.all.map((s) => s.info.id), [
      'asura',
      'mgeko',
      'toonily',
      'vortex',
      'manhuatop',
      'manhuaplus',
      'mistscans',
    ]);
  });

  test('filter label describes the selection', () {
    final registry = SourceRegistry([
      FakeSource('one', 'One'),
      FakeSource('two', 'Two'),
    ]);
    expect(sourceFilterLabel(const {}, registry), 'All sources');
    expect(sourceFilterLabel(const {'two'}, registry), 'Two');
    expect(sourceFilterLabel(const {'one', 'two'}, registry), '2 sources');
  });
}
