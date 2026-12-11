import 'dart:async';
import 'dart:collection';

/// Marks the requests made by [task] as background work, such as the check
/// for new chapters. Anything the user opens goes ahead of them.
Future<T> inBackground<T>(Future<T> Function() task) =>
    runZoned(task, zoneValues: {_background: true});

/// Whether the current request was started by [inBackground].
bool get isBackgroundRequest => Zone.current[_background] == true;

const _background = #shelp.backgroundRequest;

/// Runs requests to one site one after another, spaced by [minInterval].
/// Requests the user waits for go before background ones, whatever order
/// they were asked in.
class RequestLane {
  RequestLane({required this.minInterval});

  final Duration minInterval;

  final _user = Queue<Future<void> Function()>();
  final _background = Queue<Future<void> Function()>();
  bool _busy = false;
  DateTime? _last;

  Future<T> run<T>(Future<T> Function() task, {bool background = false}) {
    final result = Completer<T>();
    (background ? _background : _user).add(() async {
      try {
        result.complete(await task());
      } catch (e, s) {
        result.completeError(e, s);
      }
    });
    unawaited(_drain());
    return result.future;
  }

  Future<void> _drain() async {
    if (_busy) return;
    _busy = true;
    try {
      while (_user.isNotEmpty || _background.isNotEmpty) {
        final last = _last;
        if (last != null) {
          final wait = minInterval - DateTime.now().difference(last);
          if (wait > Duration.zero) await Future<void>.delayed(wait);
        }
        // Picked after the wait, so a request asked for meanwhile counts.
        final job = _user.isNotEmpty
            ? _user.removeFirst()
            : _background.removeFirst();
        try {
          await job();
        } finally {
          _last = DateTime.now();
        }
      }
    } finally {
      _busy = false;
    }
  }
}
