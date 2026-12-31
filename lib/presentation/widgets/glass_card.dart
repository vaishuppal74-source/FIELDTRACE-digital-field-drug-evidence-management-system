
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Reusable FIELDTRACE frosted glass card.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final double blur;
  final bool goldAccent;
  final bool enableBlur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 14,
    this.blur = 8,
    this.goldAccent = false,
    this.enableBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: AppColors.glassGradient,
        borderRadius: radius,
        border: Border.all(
          color: goldAccent
              ? AppColors.glassGoldBorder
              : AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: child,
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: AppColors.glassShadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: enableBlur
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: blur,
                  sigmaY: blur,
                ),
                child: content,
              )
            : content,
      ),
    );
  }
}
