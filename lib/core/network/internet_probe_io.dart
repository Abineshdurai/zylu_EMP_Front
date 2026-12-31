import 'dart:async';
import 'dart:io';

/// Native implementation performing a lightweight DNS lookup to verify
/// actual internet reachability beyond Wi-Fi/mobile interface presence.
Future<bool> probeInternetAccess(String host, Duration timeout) async {
  try {
    final lookup = await InternetAddress.lookup(host).timeout(timeout);
    return lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  } catch (_) {
    return false;
  }
}
