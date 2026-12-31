
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/error_view.dart';

import '../../providers/capture_provider.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/glass_card.dart';

import 'evidence_summary_screen.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _prepareEvidence();
      }
    });
  }

  Future<void> _prepareEvidence() async {
    if (!mounted) return;

    await context.read<CaptureProvider>().prepareEvidence();
  }

  @override
  Widget build(BuildContext context) {
    final capture = context.watch<CaptureProvider>();

    return Scaffold(
      backgroundColor: AppColors.primaryDark,

      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textOnDark,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Evidence Preparation',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnDark,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 3, total: 4),
        ),
      ),

      body: GlassBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 620,
              ),
              child: capture.errorMessage != null
                  ? Card(
                      color: AppColors.surface,
                      child: ErrorView(
                        message: capture.errorMessage!,
                        onRetry: _prepareEvidence,
                      ),
                    )
                  : capture.isAnalyzing || !capture.hasResult
                      ? const _PreparingView()
                      : _PreparedView(capture: capture),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// PREPARING EVIDENCE
// ======================================================

class _PreparingView extends StatelessWidget {
  const _PreparingView();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'STEP 03 / 04',
            style: TextStyle(
              color: AppColors.accentLight,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            height: 100,
            width: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  height: 90,
                  width: 90,
                  child: CircularProgressIndicator(
                    color: AppColors.accentLight,
                    backgroundColor: AppColors.glassBorder,
                    strokeWidth: 4,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: AppColors.glassGold,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.fingerprint,
                    color: AppColors.accentLight,
                    size: 36,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Preparing Evidence...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: AppColors.textOnDark,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Generating the evidence integrity hash and '
            'preparing the capture record.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMutedOnDark,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          const Divider(
            color: AppColors.glassBorder,
          ),

          const SizedBox(height: 12),

          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.fingerprint,
                color: AppColors.accentLight,
                size: 16,
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'SHA-256 Integrity Processing',
                  style: TextStyle(
                    color: AppColors.accentLight,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================
// EVIDENCE PREPARED
// ======================================================

class _PreparedView extends StatelessWidget {
  final CaptureProvider capture;

  const _PreparedView({
    required this.capture,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [

        // SUCCESS PANEL

        GlassCard(
          borderRadius: 20,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                'STEP 03 / 04',
                style: TextStyle(
                  color: AppColors.accentLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.negative.withValues(
                    alpha: 0.15,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.successOnDark.withValues(
                      alpha: 0.45,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.successOnDark.withValues(
                        alpha: 0.10,
                      ),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.successOnDark,
                  size: 48,
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Evidence Prepared',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOnDark,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'The captured image has been prepared for '
                'evidence record creation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMutedOnDark,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.negative.withValues(
                    alpha: 0.15,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.successOnDark.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                child: const Text(
                  'PREPARATION COMPLETE',
                  style: TextStyle(
                    color: AppColors.successOnDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // IMAGE INTEGRITY HASH

        GlassCard(
          borderRadius: 14,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.glassGold,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.glassGoldBorder,
                      ),
                    ),
                    child: const Icon(
                      Icons.fingerprint,
                      color: AppColors.accentLight,
                      size: 24,
                    ),
                  ),

                  const SizedBox(width: 12),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Image Integrity Hash',
                          style: TextStyle(
                            color: AppColors.textOnDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'SHA-256',
                          style: TextStyle(
                            color: AppColors.accentLight,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.successOnDark,
                    size: 22,
                  ),
                ],
              ),

              const SizedBox(height: 14),

              const Divider(
                color: AppColors.glassBorder,
              ),

              const SizedBox(height: 8),

              const Text(
                'SHA-256 hash generated for the captured image. '
                'The hash can be used to check image integrity.',
                style: TextStyle(
                  color: AppColors.textMutedOnDark,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // IMPORTANT DISCLAIMER

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.glassGold,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.glassGoldBorder,
            ),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: AppColors.warningOnDark,
                size: 22,
              ),

              SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'IMPORTANT NOTICE',
                      style: TextStyle(
                        color: AppColors.warningOnDark,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'This image documents the field procedure. '
                      'It does not establish chemical identity. '
                      'Laboratory confirmation is required.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // CONTINUE BUTTON

        SizedBox(
          width: double.infinity,
          child: Material(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: AppColors.goldGradient,
              ),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    SlideFadeRoute(
                      page: ChangeNotifierProvider.value(
                        value: capture,
                        child: const EvidenceSummaryScreen(),
                      ),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 17,
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Continue to Evidence Summary',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      SizedBox(width: 10),

                      Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.primaryDark,
                        size: 21,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }
}

// ======================================================
// STEP PROGRESS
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
      children: List.generate(total, (index) {
        final active = index < step;

        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(
              right: index == total - 1 ? 0 : 3,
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
