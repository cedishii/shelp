import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/core/title_normalizer.dart';

void main() {
  group('normalizeTitle', () {
    test('ignores case, punctuation and extra spaces', () {
      expect(normalizeTitle('  The Lantern-Keeper!! '), 'lantern keeper');
      expect(normalizeTitle('LANTERN   KEEPER'), 'lantern keeper');
    });

    test('drops a leading article only', () {
      expect(normalizeTitle('A Quiet Blade'), 'quiet blade');
      expect(
        normalizeTitle('Return of the Mapmaker'),
        'return of the mapmaker',
      );
      expect(normalizeTitle('The'), 'the');
    });

    test('removes edition tags in brackets', () {
      expect(normalizeTitle('Ashen Crown (Remake)'), 'ashen crown');
      expect(normalizeTitle('[Official] Ashen Crown'), 'ashen crown');
    });

    test('treats "&" and "and" alike, and drops apostrophes', () {
      expect(normalizeTitle('Salt & Ember'), normalizeTitle('Salt and Ember'));
      expect(normalizeTitle("Keeper's Oath"), 'keepers oath');
    });

    test('unifies season wording and number words', () {
      expect(normalizeTitle('Glasswing Season 2'), 'glasswing s2');
      expect(normalizeTitle('Glasswing 2nd Season'), 'glasswing s2');
      expect(normalizeTitle('Nine Quiet Blades'), '9 quiet blades');
    });

    test('strips diacritics', () {
      expect(normalizeTitle('Señor Café'), 'senor cafe');
    });

    test('keeps non-Latin names', () {
      expect(normalizeTitle('등불 지기'), '등불 지기');
    });

    test('different series stay different', () {
      expect(
        normalizeTitle('Second Tide') == normalizeTitle('Second Tide 2'),
        isFalse,
      );
    });
  });
}
