import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shelp/data/net/verification_notes.dart';

void main() {
  test('a site asking for a check is remembered across starts', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var now = DateTime(2026, 12, 13);
    VerificationNotes notes() => VerificationNotes(prefs, clock: () => now);

    expect(notes().isAsking('one.test'), isFalse);
    notes().asked('one.test');
    expect(notes().isAsking('one.test'), isTrue);
    expect(notes().isAsking('two.test'), isFalse);

    notes().passed('one.test');
    expect(notes().isAsking('one.test'), isFalse);

    notes().asked('one.test');
    now = now.add(const Duration(hours: 13));
    expect(notes().isAsking('one.test'), isFalse);
  });
}
