import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the Material theme for one brightness from the shelp tokens.
ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark
      ? ShelpColors.dark
      : ShelpColors.light;
  final text = ShelpType.textTheme(c.ink);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.bg,
    surface: c.bg,
    onSurface: c.ink,
    surfaceContainerHighest: c.raised,
    surfaceContainerHigh: c.raised,
    surfaceContainer: c.surface,
    surfaceContainerLow: c.surface,
    onSurfaceVariant: c.muted,
    outline: c.line,
    outlineVariant: c.line,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    textTheme: text,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.accent,
      height: 68,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final on = states.contains(WidgetState.selected);
        return ShelpType.body(
          13,
          on ? FontWeight.w600 : FontWeight.w500,
        ).copyWith(color: on ? c.ink : c.muted);
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final on = states.contains(WidgetState.selected);
        return IconThemeData(color: on ? c.onAccent : c.muted, size: 22);
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.raised,
      hintStyle: text.bodyLarge?.copyWith(color: c.muted),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Gap.l,
        vertical: Gap.m,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.pill),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(kTouchTarget, kTouchTarget),
        textStyle: text.labelLarge,
        shape: const StadiumBorder(),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(kTouchTarget, kTouchTarget),
        ),
        textStyle: WidgetStatePropertyAll(text.labelLarge),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.accent : c.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onAccent : c.ink,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: c.line)),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.accent,
      inactiveTrackColor: c.line,
      thumbColor: c.accent,
    ),
  );
}
