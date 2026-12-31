/// Web/fallback implementation — raw DNS lookups aren't available in browsers,
/// so HTTP calls themselves verify actual reachability.
Future<bool> probeInternetAccess(String host, Duration timeout) async => true;
