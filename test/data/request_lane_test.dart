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
    final first = Completer<void>();
    Future<void> job(String name, [Future<void>? until]) async {
      await until;
      order.add(name);
    }

    final running = lane.run(() => job('bg 1', first.future), background: true);
    final queued = [
      lane.run(() => job('bg 2'), background: true),
      lane.run(() => job('user')),
    ];
    first.complete();
    await Future.wait([running, ...queued]);
    expect(order, ['bg 1', 'user', 'bg 2']);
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
