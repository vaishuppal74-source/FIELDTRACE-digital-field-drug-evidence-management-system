
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../domain/entities/test_kit.dart';

import '../../providers/capture_provider.dart';
import '../../widgets/test_kit_card.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/glass_card.dart';

import 'photo_capture_screen.dart';

/// Step 1 of the capture flow — mandatory test kit selection.
class TestKitSelectionScreen extends StatelessWidget {
  const TestKitSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final capture = context.watch<CaptureProvider>();

    final Map<String, List<TestKit>> grouped = {};

    for (final kit in TestKitCatalogue.kits) {
      grouped.putIfAbsent(kit.category, () => []).add(kit);
    }

    return Scaffold(
      backgroundColor: AppColors.primaryDark,

      // APP BAR

      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textOnDark,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Select Test Kit',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnDark,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 1, total: 4),
        ),
      ),

      // GLASS BACKGROUND

      body: GlassBackground(
        child: Column(
          children: [

            // STEP INFORMATION

            Padding(
              padding: const EdgeInsets.fromLTRB(
                16, 16, 16, 8,
              ),
              child: GlassCard(
                borderRadius: 14,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.glassGold,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.glassGoldBorder,
                            ),
                          ),
                          child: const Icon(
                            Icons.science_outlined,
                            color: AppColors.accentLight,
                            size: 21,
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STEP 01 / 04',
                                style: TextStyle(
                                  color: AppColors.accentLight,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Test Kit Identification',
                                style: TextStyle(
                                  color: AppColors.textOnDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Container(
                      height: 1,
                      color: AppColors.glassBorder,
                    ),

                    const SizedBox(height: 12),

                    const Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.accentLight,
                        ),

                        SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            'A test kit selection is mandatory before evidence can be captured.',
                            style: TextStyle(
                              color: AppColors.textMutedOnDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // TEST KIT CATEGORIES

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: grouped.entries.expand((entry) {
                  return [
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                        top: 4,
                        left: 2,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 3,
                            height: 15,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius:
                                  BorderRadius.circular(3),
                            ),
                          ),

                          const SizedBox(width: 9),

                          Text(
                            entry.key.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.accentLight,
                              letterSpacing: 1.2,
                            ),
                          ),

                          const SizedBox(width: 12),

                          const Expanded(
                            child: Divider(
                              color: AppColors.glassBorder,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    ...entry.value.map(
                      (kit) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: TestKitCard(
                          kit: kit,
                          selected:
                              capture.selectedKit?.id == kit.id,
                          onTap: () {
                            context
                                .read<CaptureProvider>()
                                .selectKit(kit);
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ];
                }).toList(),
              ),
            ),

            // BOTTOM ACTION PANEL

            Container(
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
                border: Border(
                  top: BorderSide(
                    color: AppColors.glassBorder,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16, 12, 16, 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // SELECTION STATUS

                      Row(
                        children: [
                          Icon(
                            capture.canProceedFromKitSelection
                                ? Icons.check_circle_outline
                                : Icons.info_outline_rounded,
                            size: 16,
                            color:
                                capture.canProceedFromKitSelection
                                    ? AppColors.successOnDark
                                    : AppColors.textMutedOnDark,
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              capture.canProceedFromKitSelection
                                  ? 'Test kit selected'
                                  : 'Select a test kit to continue',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: capture
                                        .canProceedFromKitSelection
                                    ? AppColors.successOnDark
                                    : AppColors.textMutedOnDark,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // CONTINUE BUTTON

                      _GoldContinueButton(
                        enabled:
                            capture.canProceedFromKitSelection,
                        onTap: () {
                          Navigator.of(context).push(
                            SlideFadeRoute(
                              page: ChangeNotifierProvider.value(
                                value: capture,
                                child: const PhotoCaptureScreen(),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// STEP PROGRESS INDICATOR
// ======================================================

class _StepProgress extends StatelessWidget {
  final int step;
  final int total;

  const _StepProgress({
    required this.step,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i < step;

        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(
              right: i == total - 1 ? 0 : 3,
            ),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.accent
                  : AppColors.glassBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

// ======================================================
// GOLD CONTINUE BUTTON
// ======================================================

class _GoldContinueButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const _GoldContinueButton({
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(
                      alpha: 0.15,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: enabled
                  ? AppColors.goldGradient
                  : null,
              color: enabled
                  ? null
                  : AppColors.glassSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: enabled
                    ? AppColors.accent
                    : AppColors.glassBorder,
              ),
            ),
            child: InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: enabled
                            ? AppColors.primaryDark
                            : AppColors.textDisabled,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: enabled
                          ? AppColors.primaryDark
                          : AppColors.textDisabled,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
