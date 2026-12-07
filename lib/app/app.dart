import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'settings/settings_controller.dart';
import 'theme/theme.dart';

class ShelpApp extends ConsumerWidget {
  const ShelpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'shelp',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
      builder: (context, child) {
        // The user's text size multiplies the system font size.
        final media = MediaQuery.of(context);
        final system = media.textScaler.scale(16) / 16;
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(system * settings.textScale),
          ),
          child: child!,
        );
      },
    );
  }
}
