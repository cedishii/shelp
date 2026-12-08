import 'package:dio/dio.dart';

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
  if (status >= 500) return SourceOffline(sourceId, 'HTTP $status');
  return SourceChanged(sourceId, 'Unexpected HTTP $status for $url');
}

class DioSourceHttp implements SourceHttp {
  DioSourceHttp({
    Dio? dio,
    this.minInterval = const Duration(milliseconds: 900),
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

  /// Shortest gap between two requests to the same host.
  final Duration minInterval;

  final Map<String, Future<void>> _queue = {};
  final Map<String, DateTime> _lastRequest = {};

  @override
  Future<String> getText(String sourceId, Uri url) async {
    await _waitTurn(url.host);
    final Response<String> response;
    try {
      response = await _dio.getUri<String>(url);
    } on DioException catch (e) {
      throw SourceOffline(sourceId, e.message ?? e.type.name);
    }
    final body = response.data ?? '';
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

  /// Requests to one host run one after another, spaced by [minInterval].
  Future<void> _waitTurn(String host) {
    final previous = _queue[host] ?? Future<void>.value();
    final mine = previous.then((_) async {
      final last = _lastRequest[host];
      if (last != null) {
        final wait = minInterval - DateTime.now().difference(last);
        if (wait > Duration.zero) await Future<void>.delayed(wait);
      }
      _lastRequest[host] = DateTime.now();
    });
    _queue[host] = mine;
    return mine;
  }
}
