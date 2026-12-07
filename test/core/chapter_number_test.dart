import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/chapter_number.dart';

void main() {
  group('parseChapterNumber', () {
    test('reads marked chapter labels', () {
      expect(parseChapterNumber('Chapter 12'), 12);
      expect(parseChapterNumber('Ch. 7 - The Gate'), 7);
      expect(parseChapterNumber('Episode 103'), 103);
      expect(parseChapterNumber('chapter #45'), 45);
    });

    test('reads decimal and dashed parts', () {
      expect(parseChapterNumber('Chapter 12.5'), 12.5);
      expect(parseChapterNumber('Chapter 12-5'), 12.5);
    });

    test('reads a bare leading number', () {
      expect(parseChapterNumber('48'), 48);
      expect(parseChapterNumber('48: Homecoming'), 48);
    });

    test('prefers the chapter marker over other numbers', () {
      expect(parseChapterNumber('Season 2 Chapter 9'), 9);
      expect(parseChapterNumber('Vol. 3 Ch. 21'), 21);
    });

    test('returns null rather than guessing', () {
      expect(parseChapterNumber('Prologue'), isNull);
      expect(parseChapterNumber('Side story: 3 years later'), isNull);
      expect(parseChapterNumber(''), isNull);
    });
  });

  test('formatChapterNumber drops a trailing .0', () {
    expect(formatChapterNumber(12), '12');
    expect(formatChapterNumber(12.5), '12.5');
  });
}
