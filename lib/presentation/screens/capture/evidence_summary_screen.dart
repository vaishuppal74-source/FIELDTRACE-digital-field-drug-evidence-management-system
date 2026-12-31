
import 'package:material_ui/material_ui.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/error_view.dart';
import '../../../domain/enums/integrity_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/capture_provider.dart';
import '../../providers/evidence_provider.dart';
import '../../widgets/integrity_badge.dart';
import '../dashboard/dashboard_screen.dart';

class EvidenceSummaryScreen extends StatefulWidget {
  const EvidenceSummaryScreen({super.key});

  @override
  State<EvidenceSummaryScreen> createState() =>
      _EvidenceSummaryScreenState();
}

class _EvidenceSummaryScreenState extends State<EvidenceSummaryScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final capture = context.read<CaptureProvider>();

      if (!capture.hasLocation && !capture.isFetchingLocation) {
        capture.fetchCurrentLocation();
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _saveError = null;
    });

    try {
      final capture = context.read<CaptureProvider>();
      final evidenceProvider = context.read<EvidenceProvider>();
      final officer = context.read<AuthProvider>().officer;

      if (officer == null) {
        throw Exception('Session expired. Please sign in again.');
      }

      final imageBytes = capture.capturedImageBytes;

      if (imageBytes == null || imageBytes.isEmpty) {
        throw Exception('Captured evidence image is missing.');
      }

      final record = capture.buildRecord(officer);

      if (record == null) {
        throw Exception('Evidence record is incomplete.');
      }

      // Save the record and original image bytes together in IndexedDB.
      await evidenceProvider.addRecord(
        record,
        imageBytes: imageBytes,
      );

      if (!mounted) return;

      setState(() {
        _saving = false;
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _SavedDialog(
          caseNumber: record.caseNumber,
        ),
      );

      if (!mounted) return;

    
      Navigator.of(context).pushAndRemoveUntil(
        SlideFadeRoute(page: const DashboardScreen()),
        (route) => false,
      );
    } catch (e, stackTrace) {
      debugPrint('FIELDTRACE SAVE ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        _saving = false;
        _saveError = 'Save TEST: $e';
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final capture = context.watch<CaptureProvider>();

    if (!capture.hasResult ||
        capture.capturedImageBytes == null ||
        capture.selectedKit == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Evidence Summary'),
        ),
        body: const ErrorView(
          message: 'Evidence details are incomplete. Please restart the capture flow.',
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Evidence Summary'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 4, total: 4),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            capture.selectedKit!.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.memory(
                                capture.capturedImageBytes!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          const Text(
                            'Presumptive field observation',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 5),

                          const Text(
                            'This image documents the field procedure. '
                            'It does not establish chemical identity. '
                            'Laboratory confirmation is required.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),

                          const SizedBox(height: 12),
                          Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Row(
      children: [
        Icon(
          Icons.pending_outlined,
          size: 16,
          color: AppColors.textSecondary,
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'Laboratory result: Pending',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    const IntegrityBadge(
      status: IntegrityStatus.unknown,
      dense: true,
    ),
  ],
),
                          
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Case Details',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    controller: capture.caseNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Case Number *',
                      hintText: 'e.g. FIR-2026-00457',
                      prefixIcon: Icon(Icons.numbers_rounded),
                    ),
                    validator: Validators.caseNumber,
                  ),

                  // Generate a Code 128 barcode from the entered case number.
                  // The barcode is only a lookup label; it contains no case details.
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: capture.caseNumberController,
                    builder: (context, value, child) {
                      final caseNumber = value.text.trim();

                      if (caseNumber.length < 4) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.confirmation_number_outlined,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'CASE IDENTIFICATION BARCODE',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                BarcodeWidget(
                                  barcode: Barcode.code128(),
                                  data: caseNumber,
                                  width: 240,
                                  height: 86,
                                  drawText: false,
                                  backgroundColor: Colors.white,
                                  color: Colors.black,
                                ),
                                const SizedBox(height: 10),
                                SelectableText(
                                  caseNumber,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Scan to identify this evidence case',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: capture.locationController,
                    decoration: InputDecoration(
                      labelText: 'Location',
                      hintText: 'Auto-detecting GPS location...',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      suffixIcon: capture.isFetchingLocation
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(
                                Icons.my_location_rounded,
                                size: 20,
                              ),
                              tooltip: 'Re-detect current location',
                              onPressed: capture.fetchCurrentLocation,
                            ),
                      helperText: capture.hasLocation
                          ? 'GPS: ${capture.capturedLocation!.coordinatesLabel}'
                              '${capture.capturedLocation!.accuracyMeters != null ? ' (±${capture.capturedLocation!.accuracyMeters!.toStringAsFixed(0)}m)' : ''}'
                          : (capture.locationError ??
                              'Location is optional. You can enter it manually.'),
                      helperMaxLines: 2,
                      helperStyle: TextStyle(
                        color: capture.locationError != null
                            ? AppColors.negative
                            : AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: capture.notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'Additional field observations...',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.fingerprint_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'SHA-256: ${capture.sha256Hash!.substring(0, 24)}...',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_saveError != null) ...[
                    const SizedBox(height: 14),
                    InlineErrorBanner(message: _saveError!),
                  ],
                ],
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: PrimaryButton(
                label: 'Save Evidence Record',
                icon: Icons.save_outlined,
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedDialog extends StatelessWidget {
  final String caseNumber;

  const _SavedDialog({
    required this.caseNumber,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Colors.green,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Evidence Saved',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Case $caseNumber and its captured image have been saved '
            'in this browser. Laboratory confirmation is still pending.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Back to Dashboard'),
          ),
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
      children: List.generate(total, (i) {
        final active = i < step;

        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(
              right: i == total - 1 ? 0 : 3,
            ),
            color: active ? AppColors.accent : Colors.white24,
          ),
        );
      }),
    );
  }
}
