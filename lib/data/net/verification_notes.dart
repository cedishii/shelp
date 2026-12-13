import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Which sites asked for a verification only the user can complete, and
/// when. Background work leaves those alone for a while instead of loading
/// the same check on every start of the app.
class VerificationNotes {
  VerificationNotes(this._prefs, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  static const _key = 'sites_asking_verification';
  static const keepFor = Duration(hours: 12);

  Map<String, Object?> _read() {
    try {
      final json = jsonDecode(_prefs.getString(_key) ?? '{}');
      return json is Map ? json.cast<String, Object?>() : {};
    } on FormatException {
      return {};
    }
  }

  void _write(Map<String, Object?> notes) {
    _prefs.setString(_key, jsonEncode(notes)).ignore();
  }

  bool isAsking(String host) {
    final at = _read()[host];
    return at is int &&
        _now().difference(DateTime.fromMillisecondsSinceEpoch(at)) < keepFor;
  }

  void asked(String host) =>
      _write({..._read(), host: _now().millisecondsSinceEpoch});

  void passed(String host) {
    final notes = _read();
    if (notes.remove(host) != null) _write(notes);
  }

  /// The user wants every site tried again.
  void clear() => _write({});
}
