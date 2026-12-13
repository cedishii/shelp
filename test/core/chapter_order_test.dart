import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/chapter_order.dart';
import 'package:shelp/sources/api/models.dart';

ChapterInfo ch(String key, [double? number]) =>
    ChapterInfo(key: key, numberText: 'Chapter $key', number: number);

void main() {
  test('numbered chapters are ordered by number, whatever the list order', () {
    final list = [ch('c', 3), ch('a', 1), ch('b5', 2.5), ch('b', 2)];
    expect(inReadingOrder(list).map((c) => c.key), ['a', 'b', 'b5', 'c']);
  });

  test('without numbers the list is taken as newest first', () {
    final list = [ch('epilogue'), ch('two', 2), ch('one', 1)];
    expect(inReadingOrder(list).map((c) => c.key), ['one', 'two', 'epilogue']);
  });

  test('chapters sharing a number keep the source order, oldest first', () {
    final list = [ch('v2', 5), ch('v1', 5), ch('four', 4)];
    expect(inReadingOrder(list).map((c) => c.key), ['four', 'v1', 'v2']);
  });

  test('the newest open chapter skips locked ones', () {
    const locked = ChapterInfo(
      key: '3',
      numberText: 'Chapter 3',
      number: 3,
      locked: true,
    );
    expect(newestOpenOf([locked, ch('2', 2), ch('1', 1)])?.key, '2');
    expect(newestOpenOf([locked]), isNull);
  });

  test('neighbours are the chapters before and after', () {
    final list = [ch('3', 3), ch('2', 2), ch('1', 1)];
    expect(neighboursOf(list, '2').previous?.key, '1');
    expect(neighboursOf(list, '2').next?.key, '3');
    expect(neighboursOf(list, '1').previous, isNull);
    expect(neighboursOf(list, '3').next, isNull);
    expect(neighboursOf(list, 'nope'), (previous: null, next: null));
  });
}
