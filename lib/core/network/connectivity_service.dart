import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../constants/app_constants.dart';
import 'internet_probe_stub.dart'
    if (dart.library.io) 'internet_probe_io.dart';

/// Represents actual network reachability — not merely radio/interface state.
enum ConnectionStatus {
  checking,
  online,
  /// Connected to Wi-Fi/mobile/ethernet, but internet reachability check failed.
  noInternet,
  /// No active network interface detected.
  offline,
}

extension ConnectionStatusX on ConnectionStatus {
  bool get hasInternet => this == ConnectionStatus.online;
  bool get isDisconnected =>
      this == ConnectionStatus.offline || this == ConnectionStatus.noInternet;
}

/// Monitors device network interfaces via `connectivity_plus` and verifies
/// actual internet access using a lightweight DNS probe.
class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
    Future<bool> Function()? internetProbe,
  })  : _connectivity = connectivity ?? Connectivity(),
        _internetProbe = internetProbe ?? _defaultInternetProbe;

  final Connectivity _connectivity;
  final Future<bool> Function() _internetProbe;

  Stream<ConnectionStatus> get onStatusChanged => _connectivity
      .onConnectivityChanged
      .asyncMap((results) => _resolveStatus(results))
      .distinct();

  /// Checks current interface state and verifies actual internet reachability.
  Future<ConnectionStatus> checkStatus() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return await _resolveStatus(results);
    } catch (_) {
      // Fall back to direct reachability check if platform plugin fails.
      final reachable = await _internetProbe();
      return reachable ? ConnectionStatus.online : ConnectionStatus.offline;
    }
  }

  Future<bool> hasInternetAccess() async {
    final status = await checkStatus();
    return status.hasInternet;
  }

  Future<ConnectionStatus> _resolveStatus(
    List<ConnectivityResult> results,
  ) async {
    final hasInterface = results.any(
      (result) => result != ConnectivityResult.none,
    );

    if (!hasInterface) {
      return ConnectionStatus.offline;
    }

    // Never treat Wi-Fi/mobile interface presence as proof of internet access.
    final reachable = await _internetProbe();
    return reachable ? ConnectionStatus.online : ConnectionStatus.noInternet;
  }

  static Future<bool> _defaultInternetProbe() {
    return probeInternetAccess(
      AppConstants.reachabilityProbeHost,
      AppConstants.reachabilityProbeTimeout,
    );
  }
}
