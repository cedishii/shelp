import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/settings/settings_controller.dart';
import 'core/trace.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (traceOn) {
    trace('main');
    WidgetsBinding.instance.addPostFrameCallback((_) => trace('first frame'));
    SchedulerBinding.instance.addTimingsCallback((timings) {
      for (final t in timings) {
        final build = t.buildDuration.inMilliseconds;
        final raster = t.rasterDuration.inMilliseconds;
        if (build > 16 || raster > 16) {
          trace('slow frame build ${build}ms raster ${raster}ms');
        }
      }
    });
  }
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const ShelpApp(),
    ),
  );
}
