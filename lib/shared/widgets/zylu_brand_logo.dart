import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Displays the official Zylu brand logo (`assets/images/zylu_logo.png`)
/// generated directly from the uploaded `zylu-logo-transparent.svg`.
class ZyluBrandLogo extends StatelessWidget {
  const ZyluBrandLogo({
    super.key,
    this.height = 28,
    this.color = AppColors.white,
    this.subtitle,
  });

  final double height;
  final Color color;
  final String? subtitle;

  /// Aspect ratio of the original `zylu-logo-transparent.svg` (803.03 x 370.29).
  static const double _aspectRatio = 803.03 / 370.29;

  @override
  Widget build(BuildContext context) {
    final logoImage = Image.asset(
      'assets/images/zylu_logo.png',
      height: height,
      width: height * _aspectRatio,
      fit: BoxFit.contain,
      color: color == AppColors.white ? null : color,
      filterQuality: FilterQuality.high,
    );

    if (subtitle == null) {
      return logoImage;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logoImage,
        SizedBox(width: height * 0.28),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            subtitle!,
            style: TextStyle(
              color: color.withValues(alpha: 0.85),
              fontSize: height * 0.34,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}
