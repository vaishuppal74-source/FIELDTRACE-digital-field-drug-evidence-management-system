
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

/// Reusable FIELDTRACE glassmorphism background.
/// Preserves the constraints and layout of its child.
class GlassBackground extends StatelessWidget {
  final Widget child;

  const GlassBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Premium navy gradient.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
        ),

        // Subtle blue ambient glow.
        const Positioned(
          top: -120,
          right: -100,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x40143866),
                    Color(0x00143866),
                  ],
                ),
              ),
              child: SizedBox(
                width: 360,
                height: 360,
              ),
            ),
          ),
        ),

        // Subtle gold ambient glow.
        const Positioned(
          bottom: -140,
          left: -100,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x20DEB247),
                    Color(0x00DEB247),
                  ],
                ),
              ),
              child: SizedBox(
                width: 380,
                height: 380,
              ),
            ),
          ),
        ),

        // Existing screen content.
        child,
      ],
    );
  }
}
