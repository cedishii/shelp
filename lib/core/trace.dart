import 'dart:async';

/// Timing lines for measuring where time goes, printed only in builds made
/// with `--dart-define=SHELP_TRACE=true`. Off, it costs nothing.
const traceOn = bool.fromEnvironment('SHELP_TRACE');

final _clock = Stopwatch()..start();

/// Prints one timing line: milliseconds since start, then [message].
void trace(String message) {
  if (!traceOn) return;
  // ignore: avoid_print
  print('SHELPT ${_clock.elapsedMilliseconds} $message');
}

/// Runs [task] and prints how long it took under [label].
Future<T> traced<T>(String label, Future<T> Function() task) async {
  if (!traceOn) return task();
  final watch = Stopwatch()..start();
  try {
    return await task();
  } finally {
    trace('$label ${watch.elapsedMilliseconds}ms');
  }
}

/// The same for work that does not wait.
T tracedSync<T>(String label, T Function() task) {
  if (!traceOn) return task();
  final watch = Stopwatch()..start();
  try {
    return task();
  } finally {
    trace('$label ${watch.elapsedMilliseconds}ms');
  }
}
