import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/comic_kind.dart';

/// Smallest and largest text size the user can choose, as a multiplier on top
/// of the system font size.
const double kMinTextScale = 0.85;
const double kMaxTextScale = 1.30;

/// How the reader lays a chapter out.
enum ReaderMode { vertical, paged }

/// App-wide appearance settings.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.textScale = 1.0,
    this.readerMode = ReaderMode.vertical,
    this.mangaReaderMode = ReaderMode.paged,
    this.shelf = ComicKind.webtoon,
  });

  final ThemeMode themeMode;
  final double textScale;

  /// How manhwa, manhua and untyped titles open.
  final ReaderMode readerMode;

  /// How manga opens. Manga is drawn in pages, so pages are the default.
  final ReaderMode mangaReaderMode;

  /// The shelf shown in Discover, Search and the library lists.
  final ComicKind shelf;

  ReaderMode readerModeFor(ComicKind kind) =>
      kind == ComicKind.manga ? mangaReaderMode : readerMode;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? textScale,
    ReaderMode? readerMode,
    ReaderMode? mangaReaderMode,
    ComicKind? shelf,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    textScale: textScale ?? this.textScale,
    readerMode: readerMode ?? this.readerMode,
    mangaReaderMode: mangaReaderMode ?? this.mangaReaderMode,
    shelf: shelf ?? this.shelf,
  );
}

/// Overridden in `main` with the loaded instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  static const _themeKey = 'theme_mode';
  static const _scaleKey = 'text_scale';
  static const _readerKey = 'reader_mode';
  static const _mangaReaderKey = 'reader_mode_manga';
  static const _shelfKey = 'shelf';

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final mode = ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)];
    final scale = _prefs.getDouble(_scaleKey) ?? 1.0;
    return AppSettings(
      themeMode: mode ?? ThemeMode.dark,
      textScale: scale.clamp(kMinTextScale, kMaxTextScale),
      readerMode:
          ReaderMode.values.asNameMap()[_prefs.getString(_readerKey)] ??
          ReaderMode.vertical,
      mangaReaderMode:
          ReaderMode.values.asNameMap()[_prefs.getString(_mangaReaderKey)] ??
          ReaderMode.paged,
      shelf:
          ComicKind.values.asNameMap()[_prefs.getString(_shelfKey)] ??
          ComicKind.webtoon,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setString(_themeKey, mode.name);
  }

  void setTextScale(double scale) {
    final clamped = scale.clamp(kMinTextScale, kMaxTextScale);
    state = state.copyWith(textScale: clamped);
    _prefs.setDouble(_scaleKey, clamped);
  }

  void setReaderMode(ReaderMode mode, {ComicKind kind = ComicKind.webtoon}) {
    if (kind == ComicKind.manga) {
      state = state.copyWith(mangaReaderMode: mode);
      _prefs.setString(_mangaReaderKey, mode.name);
    } else {
      state = state.copyWith(readerMode: mode);
      _prefs.setString(_readerKey, mode.name);
    }
  }

  void setShelf(ComicKind shelf) {
    state = state.copyWith(shelf: shelf);
    _prefs.setString(_shelfKey, shelf.name);
  }
}
