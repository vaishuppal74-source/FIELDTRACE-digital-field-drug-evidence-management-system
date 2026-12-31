
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/error_view.dart';
import '../../providers/capture_provider.dart';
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Evidence Preparation'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 3, total: 4),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: capture.errorMessage != null
              ? ErrorView(
                  message: capture.errorMessage!,
                  onRetry: _prepareEvidence,
                )
              : capture.isAnalyzing || !capture.hasResult
                  ? const _PreparingView()
                  : _PreparedView(capture: capture),
        ),
      ),
    );
  }
}

class _PreparingView extends StatelessWidget {
  const _PreparingView();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 90,
          width: 90,
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 5,
          ),
        ),
        SizedBox(height: 28),
        Text(
          'Preparing Evidence...',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Generating the evidence integrity hash and '
          'preparing the capture record.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _PreparedView extends StatelessWidget {
  final CaptureProvider capture;

  const _PreparedView({required this.capture});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_outlined,
            color: AppColors.primary,
            size: 48,
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Evidence Prepared',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'The captured image has been prepared for evidence '
          'record creation.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.fingerprint,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Image integrity hash',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'SHA-256 hash generated for the captured image.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.amber.withValues(alpha: 0.5),
            ),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.orange,
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'This application does not identify chemical substances '
                  'from photographs. A field observation is presumptive '
                  'and requires laboratory confirmation.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'Continue to Evidence Summary',
          icon: Icons.arrow_forward_rounded,
          onPressed: () {
            Navigator.of(context).push(
              SlideFadeRoute(
                page: ChangeNotifierProvider.value(
                  value: capture,
                  child: const EvidenceSummaryScreen(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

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
            color: active ? AppColors.accent : Colors.white24,
          ),
        );
      }),
    );
  }
}
