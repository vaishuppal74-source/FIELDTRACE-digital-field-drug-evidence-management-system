
import 'package:material_ui/material_ui.dart';

/// FIELDTRACE — Premium Institutional Glassmorphism Design System.
class AppColors {
  AppColors._();

  // ==========================================
  // PRIMARY — INSTITUTIONAL NAVY
  // ==========================================

  static const Color primary = Color(0xFF0B2545);
  static const Color primaryLight = Color(0xFF143866);
  static const Color primaryDark = Color(0xFF071A31);

  static const Color navyDeep = Color(0xFF061222);
  static const Color navyMedium = Color(0xFF102A49);
  static const Color navySoft = Color(0xFF203D5D);

  // ==========================================
  // ACCENT — PREMIUM GOLD
  // ==========================================

  static const Color accent = Color(0xFFDEB247);
  static const Color accentLight = Color(0xFFF0D58A);
  static const Color accentDark = Color(0xFFB58A2B);

  // ==========================================
  // GLASSMORPHISM
  // ==========================================

  static const Color glassSurface = Color(0x1FFFFFFF);
  static const Color glassSurfaceLight = Color(0x33FFFFFF);
  static const Color glassSurfaceDark = Color(0x660B2545);

  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassHighlight = Color(0x55FFFFFF);
  static const Color glassShadow = Color(0x33000000);

  static const Color glassGold = Color(0x22DEB247);
  static const Color glassGoldBorder = Color(0x66DEB247);

  // ==========================================
  // RESULT STATUS COLOURS
  // ==========================================

  static const Color positive = Color(0xFFB3261E);
  static const Color negative = Color(0xFF1B7F4C);
  static const Color inconclusive = Color(0xFFB8860B);
  static const Color pending = Color(0xFF5C6B7A);

  // ==========================================
  // NEUTRAL SURFACES
  // ==========================================

  static const Color background = Color(0xFFF3F5F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF8F9FB);

  static const Color border = Color(0xFFDCE1E7);
  static const Color divider = Color(0xFFE6E9ED);

  // ==========================================
  // TYPOGRAPHY
  // ==========================================

  static const Color textPrimary = Color(0xFF1A2330);
  static const Color textSecondary = Color(0xFF5C6B7A);
  static const Color textDisabled = Color(0xFFA3ADB8);

  static const Color textOnDark = Color(0xFFF8FAFC);
  static const Color textMutedOnDark = Color(0xFFB4C3D5);
  static const Color textGold = Color(0xFFDEB247);

  // ==========================================
  // INTEGRITY STATUS
  // ==========================================

  static const Color integrityVerified = Color(0xFF1B7F4C);
  static const Color integrityCompromised = Color(0xFFB3261E);
  static const Color integrityUnknown = Color(0xFFB8860B);

  // Status colours for dark glass surfaces

  static const Color successOnDark = Color(0xFF6EE7A5);
  static const Color dangerOnDark = Color(0xFFFCA5A5);
  static const Color warningOnDark = Color(0xFFFCD477);

  // ==========================================
  // GRADIENTS
  // ==========================================

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      primaryDark,
      primary,
      primaryLight,
    ],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      navyDeep,
      primaryDark,
      navyMedium,
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x33FFFFFF),
      Color(0x0DFFFFFF),
    ],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      accentLight,
      accent,
      accentDark,
    ],
  );

  static const LinearGradient premiumCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF294461),
      Color(0xFF142A44),
    ],
  );
}
