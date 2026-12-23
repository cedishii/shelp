import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelp/data/net/net_errors.dart';
import 'package:shelp/data/net/request_lane.dart';
import 'package:shelp/data/net/source_http.dart';
import 'package:shelp/sources/api/exceptions.dart';

void main() {
  test('the user goes before background work asked for earlier', () async {
    final lane = RequestLane(minInterval: Duration.zero);
    final order = <String>[];
    final userFirst = Completer<void>();
    Future<void> job(String name, [Future<void>? until]) async {
      await until;
      order.add(name);
    }

    final queued = [
      lane.run(() => job('user 1', userFirst.future)),
      lane.run(() => job('bg'), background: true),
      lane.run(() => job('user 2')),
    ];
    userFirst.complete();
    await Future.wait(queued);
    expect(order, ['user 1', 'user 2', 'bg']);
  });

  test('the user does not wait for background work already running', () async {
    final lane = RequestLane(minInterval: Duration.zero);
    final order = <String>[];
    final slow = Completer<void>();
    final running = lane.run(() async {
      await slow.future;
      order.add('bg');
    }, background: true);
    await Future<void>.delayed(Duration.zero);
    await lane.run(() async => order.add('user'));
    expect(order, ['user']);
    slow.complete();
    await running;
    expect(order, ['user', 'bg']);
  });

  test('background work waits while the user has requests', () async {
    final lane = RequestLane(minInterval: Duration.zero);
    var userRunning = false;
    var overlapped = false;
    final user = lane.run(() async {
      userRunning = true;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      userRunning = false;
    });
    final bg = lane.run(() async {
      if (userRunning) overlapped = true;
    }, background: true);
    await Future.wait([user, bg]);
    expect(overlapped, isFalse);
  });

  test('the user is spaced less than background work', () async {
    final lane = RequestLane(
      minInterval: const Duration(milliseconds: 200),
      userInterval: const Duration(milliseconds: 20),
    );
    final watch = Stopwatch()..start();
    await lane.run(() async {});
    await lane.run(() async {});
    expect(watch.elapsed, lessThan(const Duration(milliseconds: 150)));
  });

  test('a failed request does not stop the ones after it', () async {
    final lane = RequestLane(minInterval: Duration.zero);
    final failed = lane.run<int>(() async => throw const RateLimited('one'));
    final next = lane.run(() async => 2);
    await expectLater(failed, throwsA(isA<RateLimited>()));
    expect(await next, 2);
  });

  test('requests are spaced out', () async {
    final lane = RequestLane(minInterval: const Duration(milliseconds: 80));
    final at = <DateTime>[];
    await Future.wait([
      for (var i = 0; i < 3; i++) lane.run(() async => at.add(DateTime.now())),
    ]);
    expect(
      at[2].difference(at[0]),
      greaterThanOrEqualTo(const Duration(milliseconds: 150)),
    );
  });

  test('background work is marked through every await inside it', () async {
    expect(isBackgroundRequest, isFalse);
    final seen = await inBackground(() async {
      await Future<void>.delayed(Duration.zero);
      return isBackgroundRequest;
    });
    expect(seen, isTrue);
    expect(isBackgroundRequest, isFalse);
  });

  test('connection errors name their cause', () {
    expect(
      offlineReasonFrom('net::ERR_INTERNET_DISCONNECTED'),
      OfflineReason.noInternet,
    );
    expect(
      offlineReasonFrom(
        "SocketException: Failed host lookup: 'asuracomic.net'",
      ),
      OfflineReason.addressNotFound,
    );
    expect(
      offlineReasonFrom('net::ERR_NAME_NOT_RESOLVED'),
      OfflineReason.addressNotFound,
    );
    expect(offlineReasonFrom('net::ERR_CONNECTION_RESET'), OfflineReason.cut);
    expect(
      offlineReasonFrom('net::ERR_CERT_AUTHORITY_INVALID'),
      OfflineReason.insecure,
    );
    expect(offlineReasonFrom('net::ERR_TIMED_OUT'), OfflineReason.timedOut);
    expect(offlineReasonFrom('something else'), OfflineReason.unknown);
  });

  test('a request without an answer says why', () {
    final options = RequestOptions(path: 'https://one.test/');
    expect(
      offlineFromDio(
        'one',
        DioException.receiveTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: options,
        ),
      ).reason,
      OfflineReason.timedOut,
    );
    expect(
      offlineFromDio(
        'one',
        DioException.connectionError(
          requestOptions: options,
          reason: "Failed host lookup: 'one.test'",
        ),
      ).reason,
      OfflineReason.addressNotFound,
    );
    expect(
      failureFor('one', Uri.parse('https://one.test/'), 502, const {}, ''),
      isA<SourceOffline>().having(
        (e) => e.reason,
        'reason',
        OfflineReason.siteError,
      ),
    );
  });
}
