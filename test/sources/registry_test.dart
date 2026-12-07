import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/features/sources/source_picker.dart';
import 'package:shelp/sources/api/models.dart';
import 'package:shelp/sources/api/registry.dart';
import 'package:shelp/sources/api/source.dart';

class FakeSource implements Source {
  FakeSource(String id, String name)
      : info = SourceInfo(id: id, name: name, baseUrl: 'https://$id.test');

  @override
  final SourceInfo info;

  @override
  Future<Paged<SeriesSummary>> browse(BrowseRequest request) async =>
      const Paged(items: [], hasMore: false);

  @override
  Future<Paged<SeriesSummary>> search(String query, {int page = 1}) async =>
      const Paged(items: [], hasMore: false);

  @override
  Future<SeriesDetails> details(String seriesKey) => throw UnimplementedError();

  @override
  Future<List<ChapterInfo>> chapters(String seriesKey) async => const [];

  @override
  Future<List<PageImage>> pages(String seriesKey, String chapterKey) async =>
      const [];
}

void main() {
  test('finds sources by id and keeps their order', () {
    final registry =
        SourceRegistry([FakeSource('one', 'One'), FakeSource('two', 'Two')]);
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

  test('the built-in registry starts empty', () {
    expect(SourceRegistry(builtInSources()).isEmpty, isTrue);
  });

  test('filter label describes the selection', () {
    final registry =
        SourceRegistry([FakeSource('one', 'One'), FakeSource('two', 'Two')]);
    expect(sourceFilterLabel(const {}, registry), 'All sources');
    expect(sourceFilterLabel(const {'two'}, registry), 'Two');
    expect(sourceFilterLabel(const {'one', 'two'}, registry), '2 sources');
  });
}
