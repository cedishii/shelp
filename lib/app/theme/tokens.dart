import 'package:flutter/material.dart';

/// Spacing scale, in logical pixels.
abstract final class Gap {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 28;
}

/// Corner radii.
abstract final class Radii {
  static const double cover = 14;
  static const double card = 18;
  static const double pill = 999;
}

/// Minimum size of anything tappable.
const double kTouchTarget = 48;

/// The colour roles every screen uses. Never use raw colours in widgets.
@immutable
class ShelpColors extends ThemeExtension<ShelpColors> {
  const ShelpColors({
    required this.bg,
    required this.surface,
    required this.raised,
    required this.line,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.danger,
  });

  final Color bg;
  final Color surface;
  final Color raised;
  final Color line;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color danger;

  // The brand: orange #E2703A, ink #1F2430, paper #F4F1EA. Text on the
  // orange is ink, not white, so labels stay readable.
  static const dark = ShelpColors(
    bg: Color(0xFF171A22),
    surface: Color(0xFF1F2430),
    raised: Color(0xFF2A303D),
    line: Color(0xFF353C4B),
    ink: Color(0xFFF4F1EA),
    muted: Color(0xFFABAEB8),
    accent: Color(0xFFE2703A),
    onAccent: Color(0xFF1F2430),
    danger: Color(0xFFFF9C8F),
  );

  static const light = ShelpColors(
    bg: Color(0xFFF4F1EA),
    surface: Color(0xFFFBF9F5),
    raised: Color(0xFFEAE5DA),
    line: Color(0xFFDCD5C7),
    ink: Color(0xFF1F2430),
    muted: Color(0xFF5E6472),
    accent: Color(0xFFE2703A),
    onAccent: Color(0xFF1F2430),
    danger: Color(0xFFB3261E),
  );

  static ShelpColors of(BuildContext context) =>
      Theme.of(context).extension<ShelpColors>()!;

  @override
  ShelpColors copyWith() => this;

  @override
  ShelpColors lerp(ShelpColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return ShelpColors(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      raised: mix(raised, other.raised),
      line: mix(line, other.line),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      danger: mix(danger, other.danger),
    );
  }
}

/// Text styles. Both fonts are variable fonts, so the weight is set on the
/// `wght` axis as well as through [FontWeight].
abstract final class ShelpType {
  static TextStyle _style(
    String family,
    double size,
    FontWeight weight, {
    double height = 1.35,
    double spacing = 0,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      letterSpacing: spacing,
    );
  }

  static TextStyle display(double size) => _style(
    'SpaceGrotesk',
    size,
    FontWeight.w700,
    height: 1.1,
    spacing: -0.02 * size,
  );

  static TextStyle body(double size, [FontWeight weight = FontWeight.w400]) =>
      _style('Inter', size, weight);

  static TextTheme textTheme(Color ink) {
    return TextTheme(
      headlineMedium: display(28),
      titleLarge: display(19),
      titleMedium: body(15, FontWeight.w600),
      bodyLarge: body(16),
      bodyMedium: body(14),
      bodySmall: body(13),
      labelLarge: body(14, FontWeight.w600),
      labelMedium: body(13, FontWeight.w600),
    ).apply(bodyColor: ink, displayColor: ink);
  }
}
