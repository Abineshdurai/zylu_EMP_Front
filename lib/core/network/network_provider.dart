import 'dart:async';

import 'package:flutter/foundation.dart';

import 'connectivity_service.dart';

/// Exposes live internet reachability status to the widget tree.
class NetworkProvider extends ChangeNotifier {
  NetworkProvider({required this._connectivityService});

  final ConnectivityService _connectivityService;
  StreamSubscription<ConnectionStatus>? _subscription;

  ConnectionStatus _status = ConnectionStatus.checking;
  bool _isChecking = false;

  ConnectionStatus get status => _status;
  bool get isChecking => _isChecking;
  bool get isOnline => _status.hasInternet;
  bool get isOfflineBannerVisible => _status.isDisconnected;

  /// Begins listening to connectivity updates and performs an initial probe.
  Future<void> initialize() async {
    _subscription?.cancel();
    _subscription = _connectivityService.onStatusChanged.listen(
      (newStatus) {
        if (newStatus != _status) {
          _status = newStatus;
          notifyListeners();
        }
      },
    );
    await checkConnection();
  }

  /// Re-checks actual internet connectivity on demand (e.g., Retry button).
  Future<ConnectionStatus> checkConnection() async {
    if (_isChecking) return _status;
    _isChecking = true;
    notifyListeners();

    try {
      _status = await _connectivityService.checkStatus();
    } finally {
      _isChecking = false;
      notifyListeners();
    }
    return _status;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
