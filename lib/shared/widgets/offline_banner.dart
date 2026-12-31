import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/network_provider.dart';

/// Animated top banner shown when the device is offline or lacks real internet access.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkProvider>(
      builder: (context, network, _) {
        final visible = network.isOfflineBannerVisible;
        final message = network.status == ConnectionStatus.noInternet
            ? 'Connected to a network, but internet is unreachable.'
            : 'You are offline. Changes require an active internet connection.';

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topCenter,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: visible
              ? Material(
                  key: ValueKey(network.status),
                  color: AppColors.error,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs + 2,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            color: AppColors.white,
                            size: 18,
                          ),
                          const SizedBox(width: AppSpacing.xs + 2),
                          Expanded(
                            child: Text(
                              message,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          TextButton(
                            onPressed: network.isChecking
                                ? null
                                : () async {
                                    final result =
                                        await network.checkConnection();
                                    if (result.hasInternet) {
                                      onRetry?.call();
                                    }
                                  },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 30),
                              backgroundColor:
                                  AppColors.white.withValues(alpha: 0.16),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.smAll,
                              ),
                            ),
                            child: network.isChecking
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Text(
                                    'Retry',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('online')),
        );
      },
    );
  }
}
