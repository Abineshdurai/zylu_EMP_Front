/// Application-wide constants shared across features.
abstract final class AppConstants {
  // Pagination defaults
  static const int defaultPage = 1;
  static const int defaultPerPage = 10;
  static const List<int> pageSizeOptions = [5, 10, 20, 50];

  // Search debounce duration
  static const Duration searchDebounceDuration = Duration(milliseconds: 350);

  // Tenure highlight threshold: Active employees strictly > 5 completed years
  static const int tenureHighlightThresholdYears = 5;

  // Connectivity reachability probe host
  static const String reachabilityProbeHost = 'one.one.one.one';
  static const Duration reachabilityProbeTimeout = Duration(seconds: 4);

  // Responsive layout breakpoints
  static const double tabletBreakpoint = 700;
  static const double desktopBreakpoint = 1024;
  static const double maxContentWidth = 1120;
}
