import 'package:dio/dio.dart';

import '../../core/trace.dart';
import 'net_errors.dart';
import 'request_lane.dart';

import '../../sources/api/exceptions.dart';

/// How sources fetch pages in HTTP mode. Pure Dart, so sources can be checked
/// from the command line as well as inside the app.
abstract interface class SourceHttp {
  /// Returns the page body, or throws a [SourceException].
  Future<String> getText(String sourceId, Uri url);
}

const _userAgent =
    'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) '
    'Chrome/130.0 Mobile Safari/537.36';

/// Turns a response into the failure it represents, or null when it is fine.
///
/// A verification page is reported as [ChallengeRequired]; it is never worked
/// around here. The user completes it in the in-app browser.
SourceException? failureFor(
  String sourceId,
  Uri url,
  int status,
  Map<String, List<String>> headers,
  String body,
) {
  if (status >= 200 && status < 300) return null;

  String header(String name) =>
      (headers[name] ?? const []).join(',').toLowerCase();
  final fromCloudflare = header('server').contains('cloudflare');
  final looksLikeChallenge =
      header('cf-mitigated').contains('challenge') ||
      body.contains('Just a moment') ||
      body.contains('challenge-platform');

  if ((status == 403 || status == 503) &&
      (fromCloudflare || looksLikeChallenge)) {
    return ChallengeRequired(sourceId, url: url.toString());
  }
  if (status == 404) return SourceNotFound(sourceId, url.toString());
  if (status == 429) return RateLimited(sourceId);
  if (status >= 500) {
    return SourceOffline.because(
      OfflineReason.siteError,
      sourceId,
      'HTTP $status',
    );
  }
  return SourceChanged(sourceId, 'Unexpected HTTP $status for $url');
}

/// The failure a request that got no answer represents.
SourceOffline offlineFromDio(String sourceId, DioException e) {
  final text = '${e.error ?? ''} ${e.message ?? ''}';
  final reason = switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => OfflineReason.timedOut,
    DioExceptionType.badCertificate => OfflineReason.insecure,
    _ => offlineReasonFrom(text),
  };
  return SourceOffline.because(reason, sourceId, text.trim());
}

class DioSourceHttp implements SourceHttp {
  DioSourceHttp({
    Dio? dio,
    this.minInterval = const Duration(milliseconds: 900),
    this.userInterval = const Duration(milliseconds: 300),
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 30),
               headers: {'User-Agent': _userAgent},
               responseType: ResponseType.plain,
               validateStatus: (_) => true,
             ),
           );

  final Dio _dio;

  /// Shortest gap before a background request to a host.
  final Duration minInterval;

  /// The same for a request the user waits for.
  final Duration userInterval;

  /// How long a background request may wait for an answer. Shorter than
  /// the usual limit, since a page the user opens may wait behind it.
  static const backgroundTimeout = Duration(seconds: 15);

  final Map<String, RequestLane> _lanes = {};

  @override
  Future<String> getText(String sourceId, Uri url) {
    final background = isBackgroundRequest;
    final lane = _lanes.putIfAbsent(
      url.host,
      () => RequestLane(
        minInterval: minInterval,
        userInterval: userInterval,
        name: url.host,
      ),
    );
    return lane.run(
      () => _get(sourceId, url, background),
      background: background,
    );
  }

  Future<String> _get(String sourceId, Uri url, bool background) async {
    final Response<String> response;
    final watch = Stopwatch()..start();
    try {
      response = await _dio.getUri<String>(
        url,
        options: background ? Options(receiveTimeout: backgroundTimeout) : null,
      );
    } on DioException catch (e) {
      throw offlineFromDio(sourceId, e);
    }
    final body = response.data ?? '';
    trace(
      'http ${response.statusCode} ${watch.elapsedMilliseconds}ms '
      '${body.length ~/ 1024}KB $url',
    );
    final failure = failureFor(
      sourceId,
      url,
      response.statusCode ?? 0,
      response.headers.map,
      body,
    );
    if (failure != null) throw failure;
    return body;
  }
}
