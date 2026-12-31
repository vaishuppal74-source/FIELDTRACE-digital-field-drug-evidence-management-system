import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

/// Whether the stored evidence hash still matches the recomputed hash.
enum IntegrityStatus { verified, compromised, unknown }

extension IntegrityStatusX on IntegrityStatus {
  String get label {
    switch (this) {
      case IntegrityStatus.verified:
        return 'Integrity Verified';
      case IntegrityStatus.compromised:
        return 'Integrity Compromised';
      case IntegrityStatus.unknown:
        return 'Not Yet Verified';
    }
  }

  Color get color {
    switch (this) {
      case IntegrityStatus.verified:
        return AppColors.integrityVerified;
      case IntegrityStatus.compromised:
        return AppColors.integrityCompromised;
      case IntegrityStatus.unknown:
        return AppColors.integrityUnknown;
    }
  }

  IconData get icon {
    switch (this) {
      case IntegrityStatus.verified:
        return Icons.shield_rounded;
      case IntegrityStatus.compromised:
        return Icons.gpp_bad_rounded;
      case IntegrityStatus.unknown:
        return Icons.gpp_maybe_rounded;
    }
  }
}
