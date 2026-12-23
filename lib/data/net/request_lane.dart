import 'dart:async';
import 'dart:collection';

import '../../core/trace.dart';

/// Marks the requests made by [task] as background work, such as the check
/// for new chapters. Anything the user opens goes ahead of them.
Future<T> inBackground<T>(Future<T> Function() task) =>
    runZoned(task, zoneValues: {_background: true});

/// Whether the current request was started by [inBackground].
bool get isBackgroundRequest => Zone.current[_background] == true;

const _background = #shelp.backgroundRequest;

/// Runs requests to one site: the user's one after another, background work
/// one after another, and never more than one of each at a time.
///
/// A request the user waits for never waits for background work: it starts
/// beside a background request that is already running, and background work
/// starts only while the user has nothing waiting or running. Starts are
/// spaced out, by [minInterval] for background work and by [userInterval]
/// for the user's requests, so a site is never asked in a burst.
class RequestLane {
  RequestLane({
    required this.minInterval,
    Duration? userInterval,
    this.name = 'lane',
  }) : userInterval = userInterval ?? minInterval;

  /// Shortest gap before a background request starts.
  final Duration minInterval;

  /// Shortest gap before a request of the user's starts.
  final Duration userInterval;

  /// Names the lane in timing lines.
  final String name;

  final _user = Queue<Future<void> Function()>();
  final _background = Queue<Future<void> Function()>();
  bool _userBusy = false;
  bool _backgroundBusy = false;
  DateTime? _lastStart;

  /// Wakes the background loop when the user's queue empties.
  Completer<void>? _userIdle;

  Future<T> run<T>(Future<T> Function() task, {bool background = false}) {
    final result = Completer<T>();
    final asked = traceOn ? (Stopwatch()..start()) : null;
    (background ? _background : _user).add(() async {
      if (asked != null) {
        trace(
          'lane $name ${background ? 'bg' : 'user'} waited '
          '${asked.elapsedMilliseconds}ms',
        );
      }
      try {
        result.complete(await task());
      } catch (e, s) {
        result.completeError(e, s);
      }
    });
    unawaited(background ? _drainBackground() : _drainUser());
    return result.future;
  }

  Future<void> _spaced(Duration gap) async {
    final last = _lastStart;
    if (last == null) return;
    final wait = gap - DateTime.now().difference(last);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
  }

  Future<void> _drainUser() async {
    if (_userBusy) return;
    _userBusy = true;
    try {
      while (_user.isNotEmpty) {
        await _spaced(userInterval);
        final job = _user.removeFirst();
        _lastStart = DateTime.now();
        await job();
      }
    } finally {
      _userBusy = false;
      _userIdle?.complete();
      _userIdle = null;
    }
  }

  Future<void> _drainBackground() async {
    if (_backgroundBusy) return;
    _backgroundBusy = true;
    try {
      while (_background.isNotEmpty) {
        // The user's requests go first; wait while there are any.
        while (_userBusy || _user.isNotEmpty) {
          await (_userIdle ??= Completer<void>()).future;
        }
        await _spaced(minInterval);
        // The user may have asked for something during the wait.
        if (_userBusy || _user.isNotEmpty) continue;
        final job = _background.removeFirst();
        _lastStart = DateTime.now();
        await job();
      }
    } finally {
      _backgroundBusy = false;
    }
  }
}
