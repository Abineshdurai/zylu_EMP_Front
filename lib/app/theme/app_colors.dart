import 'package:material_ui/material_ui.dart';

/// Centralized color palette derived from the Zylu brand identity.
///
/// Primary visual language uses matte obsidian charcoal and crisp white with
/// subtle neutral greys. Emerald green is reserved exclusively for highlighting
/// Active employees with more than 5 completed years of service.
abstract final class AppColors {
  // Brand / Zylu Monochrome Core
  static const Color obsidian = Color(0xFF111214);
  static const Color obsidianElevated = Color(0xFF1B1D21);
  static const Color obsidianSoft = Color(0xFF26292E);
  static const Color white = Color(0xFFFFFFFF);

  // Surfaces & Backgrounds
  static const Color scaffoldBackground = Color(0xFFF6F7F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F2F4);
  static const Color surfaceSubtle = Color(0xFFFAFAFB);

  // Borders & Dividers
  static const Color border = Color(0xFFE4E6EA);
  static const Color borderStrong = Color(0xFFCBD0D8);
  static const Color divider = Color(0xFFECEEF1);

  // Typography
  static const Color textPrimary = Color(0xFF111214);
  static const Color textSecondary = Color(0xFF525866);
  static const Color textMuted = Color(0xFF868C98);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFA0A6B1);

  // Green Highlight — strictly for Active employees with > 5 years of service
  static const Color tenureGreenPrimary = Color(0xFF0E8A55);
  static const Color tenureGreenDark = Color(0xFF0A663F);
  static const Color tenureGreenSurface = Color(0xFFECF9F2);
  static const Color tenureGreenSurfaceStrong = Color(0xFFD5F3E3);
  static const Color tenureGreenBorder = Color(0xFF7FD1AA);
  static const Color tenureGreenAccentBar = Color(0xFF12A164);

  // Semantic Status Tokens (kept restrained so green highlight stands out)
  static const Color activeNeutralBg = Color(0xFFEEF2F6);
  static const Color activeNeutralBorder = Color(0xFFD0D7E2);
  static const Color activeNeutralText = Color(0xFF1E293B);

  static const Color inactiveBg = Color(0xFFF4F4F5);
  static const Color inactiveBorder = Color(0xFFD4D4D8);
  static const Color inactiveText = Color(0xFF52525B);

  // Feedback Colors
  static const Color success = Color(0xFF0E8A55);
  static const Color error = Color(0xFFC82829);
  static const Color errorSurface = Color(0xFFFDF2F2);
  static const Color errorBorder = Color(0xFFF3B7B7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFFCD34D);
  static const Color info = Color(0xFF1F2937);
}
