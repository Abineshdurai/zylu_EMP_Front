import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/api/api_client.dart';
import '../core/network/connectivity_service.dart';
import '../core/network/network_provider.dart';
import '../features/employees/providers/employee_provider.dart';
import '../features/employees/repositories/employee_repository.dart';
import '../features/employees/services/employee_api_service.dart';
import '../shared/widgets/offline_banner.dart';
import 'config/app_config.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';
import 'theme/app_theme.dart';

/// Root widget composing dependencies, state management, theming,
/// offline banner monitoring, and GoRouter navigation.
class ZyluEmsApp extends StatefulWidget {
  const ZyluEmsApp({
    super.key,
    this.employeeProvider,
    this.networkProvider,
    this.initialLocation = RoutePaths.splash,
  });

  final EmployeeProvider? employeeProvider;
  final NetworkProvider? networkProvider;
  final String initialLocation;

  @override
  State<ZyluEmsApp> createState() => _ZyluEmsAppState();
}

class _ZyluEmsAppState extends State<ZyluEmsApp> {
  late final GoRouter _router;
  late final ConnectivityService _connectivityService;
  late final NetworkProvider _networkProvider;
  late final EmployeeProvider _employeeProvider;
  late final bool _ownsNetworkProvider;
  late final bool _ownsEmployeeProvider;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter(initialLocation: widget.initialLocation);
    _connectivityService = ConnectivityService();

    if (widget.networkProvider != null) {
      _networkProvider = widget.networkProvider!;
      _ownsNetworkProvider = false;
    } else {
      _networkProvider = NetworkProvider(
        connectivityService: _connectivityService,
      )..initialize();
      _ownsNetworkProvider = true;
    }

    if (widget.employeeProvider != null) {
      _employeeProvider = widget.employeeProvider!;
      _ownsEmployeeProvider = false;
    } else {
      final apiClient = ApiClient();
      final apiService = EmployeeApiService(apiClient: apiClient);
      final repository = EmployeeRepository(
        apiService: apiService,
        connectivityService: _connectivityService,
        enableMockFallback: AppConfig.enableMockFallback,
      );
      _employeeProvider = EmployeeProvider(repository: repository);
      _ownsEmployeeProvider = true;
    }
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsNetworkProvider) _networkProvider.dispose();
    if (_ownsEmployeeProvider) _employeeProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<NetworkProvider>.value(value: _networkProvider),
        ChangeNotifierProvider<EmployeeProvider>.value(
          value: _employeeProvider,
        ),
      ],
      child: MaterialApp.router(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
        builder: (context, child) {
          return Column(
            children: [
              OfflineBanner(
                onRetry: () => _employeeProvider.refresh(),
              ),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          );
        },
      ),
    );
  }
}
