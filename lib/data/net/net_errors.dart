import '../../sources/api/exceptions.dart';

/// Why a connection failed, read from the error text the network layer
/// gives. Covers Dart's socket errors and the browser's net::ERR_ codes.
OfflineReason offlineReasonFrom(String text) {
  final t = text.toLowerCase();
  bool any(List<String> words) => words.any(t.contains);
  if (any([
    'internet_disconnected',
    'network is unreachable',
    'no route to host',
    'address_unreachable',
  ])) {
    return OfflineReason.noInternet;
  }
  if (any([
    'failed host lookup',
    'name_not_resolved',
    'no address associated',
    'nodename nor servname',
  ])) {
    return OfflineReason.addressNotFound;
  }
  if (any(['timed out', 'timed_out', 'timeout'])) {
    return OfflineReason.timedOut;
  }
  if (any(['handshake', 'certificate', 'err_cert', 'err_ssl'])) {
    return OfflineReason.insecure;
  }
  if (any([
    'connection refused',
    'connection reset',
    'connection closed',
    'connection_refused',
    'connection_reset',
    'connection_closed',
    'connection_aborted',
    'connection_failed',
    'network_changed',
    'empty_response',
    'broken pipe',
  ])) {
    return OfflineReason.cut;
  }
  return OfflineReason.unknown;
}
