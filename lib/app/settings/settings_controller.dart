import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Smallest and largest text size the user can choose, as a multiplier on top
/// of the system font size.
const double kMinTextScale = 0.85;
const double kMaxTextScale = 1.30;

/// App-wide appearance settings.
@immutable
class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.dark, this.textScale = 1.0});

  final ThemeMode themeMode;
  final double textScale;

  AppSettings copyWith({ThemeMode? themeMode, double? textScale}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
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

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final mode = ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)];
    final scale = _prefs.getDouble(_scaleKey) ?? 1.0;
    return AppSettings(
      themeMode: mode ?? ThemeMode.dark,
      textScale: scale.clamp(kMinTextScale, kMaxTextScale),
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
}
