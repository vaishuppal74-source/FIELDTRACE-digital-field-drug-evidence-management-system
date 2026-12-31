import 'package:material_ui/material_ui.dart';

/// Centralised colour palette — professional government / institutional style.
class AppColors {
  AppColors._();

  // Primary — Institutional Navy
  static const Color primary = Color(0xFF0B2545);
  static const Color primaryLight = Color(0xFF13315C);
  static const Color primaryDark = Color(0xFF071A33);

  // Accent — Ceremonial Gold (used sparingly for emphasis / integrity marks)
  static const Color accent = Color(0xFFC9A227);
  static const Color accentLight = Color(0xFFE0C158);

  // Result status colours
  static const Color positive = Color(0xFFB3261E);
  static const Color negative = Color(0xFF1B7F4C);
  static const Color inconclusive = Color(0xFFB8860B);
  static const Color pending = Color(0xFF5C6B7A);

  // Neutrals
  static const Color background = Color(0xFFF3F5F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF8F9FB);
  static const Color border = Color(0xFFDCE1E7);
  static const Color divider = Color(0xFFE6E9ED);
  static const Color textPrimary = Color(0xFF1A2330);
  static const Color textSecondary = Color(0xFF5C6B7A);
  static const Color textDisabled = Color(0xFFA3ADB8);

  // Integrity
  static const Color integrityVerified = Color(0xFF1B7F4C);
  static const Color integrityCompromised = Color(0xFFB3261E);
  static const Color integrityUnknown = Color(0xFFB8860B);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, primaryLight],
  );
}
