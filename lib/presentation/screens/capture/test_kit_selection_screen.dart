import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../domain/entities/test_kit.dart';
import '../../providers/capture_provider.dart';
import '../../widgets/test_kit_card.dart';
import 'photo_capture_screen.dart';

/// Step 1 of the capture flow — mandatory test kit selection.
/// The officer cannot proceed to photo capture without choosing a kit.
class TestKitSelectionScreen extends StatelessWidget {
  const TestKitSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final capture = context.watch<CaptureProvider>();

    // Group kits by category for a clearer, scannable list.
    final Map<String, List<TestKit>> grouped = {};
    for (final kit in TestKitCatalogue.kits) {
      grouped.putIfAbsent(kit.category, () => []).add(kit);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Select Test Kit'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: _StepProgress(step: 1, total: 4),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.primary.withValues(alpha:0.04),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'A test kit selection is mandatory before evidence can be captured.',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: grouped.entries.expand((entry) {
                return [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 4, left: 2),
                    child: Text(
                      entry.key.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDisabled,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  ...entry.value.map(
                    (kit) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TestKitCard(
                        kit: kit,
                        selected: capture.selectedKit?.id == kit.id,
                        onTap: () => context.read<CaptureProvider>().selectKit(kit),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ];
              }).toList(),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: PrimaryButton(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: capture.canProceedFromKitSelection
                    ? () {
                        Navigator.of(context).push(
                          SlideFadeRoute(
                            page: ChangeNotifierProvider.value(
                              value: capture,
                              child: const PhotoCaptureScreen(),
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  final int step;
  final int total;
  const _StepProgress({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i < step;
        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : 3),
            color: active ? AppColors.accent : Colors.white24,
          ),
        );
      }),
    );
  }
}
