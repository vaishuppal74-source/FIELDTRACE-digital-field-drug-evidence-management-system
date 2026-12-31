
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/test_kit.dart';

/// Selectable glass card representing a single test kit.
class TestKitCard extends StatelessWidget {
  final TestKit kit;
  final bool selected;
  final VoidCallback onTap;

  const TestKitCard({
    super.key,
    required this.kit,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,

        // GLASS CARD SURFACE

        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0x33DEB247),
                    Color(0x15143866),
                  ],
                )
              : AppColors.glassGradient,

          borderRadius: BorderRadius.circular(14),

          border: Border.all(
            color: selected
                ? AppColors.accent
                : AppColors.glassBorder,
            width: selected ? 1.6 : 1,
          ),

          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppColors.accent.withValues(alpha: 0.12)
                  : AppColors.glassShadow,
              blurRadius: selected ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,

          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,

            child: Padding(
              padding: const EdgeInsets.all(14),

              child: Row(
                children: [

                  // TEST KIT ICON

                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      gradient: selected
                          ? AppColors.goldGradient
                          : null,

                      color: selected
                          ? null
                          : AppColors.glassSurfaceLight,

                      borderRadius: BorderRadius.circular(10),

                      border: Border.all(
                        color: selected
                            ? AppColors.accentLight
                            : AppColors.glassBorder,
                      ),
                    ),

                    child: Icon(
                      kit.icon,
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.accentLight,
                      size: 22,
                    ),
                  ),

                  const SizedBox(width: 14),

                  // TEST KIT INFORMATION

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        // KIT NAME

                        Text(
                          kit.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: selected
                                ? AppColors.accentLight
                                : AppColors.textOnDark,
                          ),
                        ),

                        const SizedBox(height: 3),

                        // CATEGORY LABEL

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),

                          decoration: BoxDecoration(
                            color: AppColors.glassGold,
                            borderRadius:
                                BorderRadius.circular(6),

                            border: Border.all(
                              color: AppColors.glassGoldBorder,
                              width: 0.7,
                            ),
                          ),

                          child: Text(
                            kit.category,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentLight,
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),

                        // KIT DESCRIPTION

                        Text(
                          kit.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMutedOnDark,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // SELECTION INDICATOR

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),

                    child: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,

                      key: ValueKey(selected),

                      color: selected
                          ? AppColors.accent
                          : AppColors.textMutedOnDark,

                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
