
import 'package:material_ui/material_ui.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/error_view.dart';
import '../../../domain/enums/integrity_status.dart';

import '../../providers/auth_provider.dart';
import '../../providers/capture_provider.dart';
import '../../providers/evidence_provider.dart';

import '../../widgets/integrity_badge.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/glass_card.dart';

import '../dashboard/dashboard_screen.dart';

class EvidenceSummaryScreen extends StatefulWidget {
  const EvidenceSummaryScreen({super.key});

  @override
  State<EvidenceSummaryScreen> createState() =>
      _EvidenceSummaryScreenState();
}

class _EvidenceSummaryScreenState
    extends State<EvidenceSummaryScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final capture = context.read<CaptureProvider>();

      if (!capture.hasLocation &&
          !capture.isFetchingLocation) {
        capture.fetchCurrentLocation();
      }
    });
  }

  // SAVE EVIDENCE

  Future<void> _save() async {
    if (_saving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _saving = true;
      _saveError = null;
    });

    try {
      final capture = context.read<CaptureProvider>();
      final evidenceProvider =
          context.read<EvidenceProvider>();
      final officer = context.read<AuthProvider>().officer;

      if (officer == null) {
        throw Exception(
          'Session expired. Please sign in again.',
        );
      }

      final imageBytes = capture.capturedImageBytes;

      if (imageBytes == null || imageBytes.isEmpty) {
        throw Exception(
          'Captured evidence image is missing.',
        );
      }

      final record = capture.buildRecord(officer);

      if (record == null) {
        throw Exception(
          'Evidence record is incomplete.',
        );
      }

      // Preserve original image bytes and record in IndexedDB.

      await evidenceProvider.addRecord(
        record,
        imageBytes: imageBytes,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _SavedDialog(
          caseNumber: record.caseNumber,
        ),
      );

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        SlideFadeRoute(
          page: const DashboardScreen(),
        ),
        (route) => false,
      );
    } catch (e, stackTrace) {
      debugPrint('FIELDTRACE SAVE ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        _saving = false;
        _saveError = 'Could not save evidence: $e';
      });
    }
  }

  // DARK INPUT FIELD DECORATION

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,

      labelStyle: const TextStyle(
        color: AppColors.textMutedOnDark,
        fontSize: 13,
      ),

      floatingLabelStyle: const TextStyle(
        color: AppColors.accentLight,
        fontWeight: FontWeight.w600,
      ),

      hintStyle: const TextStyle(
        color: AppColors.textDisabled,
        fontSize: 12,
      ),

      prefixIcon: Icon(
        icon,
        color: AppColors.accentLight,
        size: 21,
      ),

      filled: true,
      fillColor: AppColors.glassSurface,

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.glassBorder,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.accent,
          width: 1.5,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.dangerOnDark,
        ),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.dangerOnDark,
          width: 1.5,
        ),
      ),

      errorStyle: const TextStyle(
        color: AppColors.dangerOnDark,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final capture = context.watch<CaptureProvider>();

    if (!capture.hasResult ||
        capture.capturedImageBytes == null ||
        capture.selectedKit == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryDark,
        appBar: AppBar(
          title: const Text('Evidence Summary'),
        ),
        body: GlassBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: AppColors.surface,
                child: const ErrorView(
                  message:
                      'Evidence details are incomplete. '
                      'Please restart the capture flow.',
                ),
              ),
            ),
          ),
        ),
      );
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
          'Evidence Summary',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnDark,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 4, total: 4),
        ),
      ),

      // MAIN BACKGROUND

      body: GlassBackground(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 760,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [

                            // STEP INFORMATION

                            GlassCard(
                              borderRadius: 14,
                              padding:
                                  const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.glassGold,
                                      borderRadius:
                                          BorderRadius.circular(
                                        11,
                                      ),
                                      border: Border.all(
                                        color: AppColors
                                            .glassGoldBorder,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.assignment_outlined,
                                      color:
                                          AppColors.accentLight,
                                      size: 23,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                          'STEP 04 / 04',
                                          style: TextStyle(
                                            color: AppColors
                                                .accentLight,
                                            fontSize: 10,
                                            fontWeight:
                                                FontWeight.w800,
                                            letterSpacing: 1.2,
                                          ),
                                        ),

                                        SizedBox(height: 4),

                                        Text(
                                          'Finalize Evidence Record',
                                          style: TextStyle(
                                            color: AppColors
                                                .textOnDark,
                                            fontSize: 15,
                                            fontWeight:
                                                FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // CAPTURED EVIDENCE

                            GlassCard(
                              borderRadius: 16,
                              padding:
                                  const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const _SectionHeading(
                                    icon: Icons.image_outlined,
                                    title: 'CAPTURED EVIDENCE',
                                  ),

                                  const SizedBox(height: 14),

                                  Text(
                                    capture.selectedKit!.name,
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.w800,
                                      fontSize: 15,
                                      color:
                                          AppColors.textOnDark,
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(
                                      12,
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: Image.memory(
                                        capture
                                            .capturedImageBytes!,
                                        fit: BoxFit.contain,
                                        width: double.infinity,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  const Text(
                                    'Presumptive field observation',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.w700,
                                      fontSize: 13,
                                      color:
                                          AppColors.textOnDark,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Container(
                                    padding:
                                        const EdgeInsets.all(
                                      12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.glassGold,
                                      borderRadius:
                                          BorderRadius.circular(
                                        10,
                                      ),
                                      border: Border.all(
                                        color: AppColors
                                            .glassGoldBorder,
                                      ),
                                    ),
                                    child: const Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Icon(
                                          Icons
                                              .info_outline_rounded,
                                          size: 19,
                                          color: AppColors
                                              .warningOnDark,
                                        ),

                                        SizedBox(width: 10),

                                        Expanded(
                                          child: Text(
                                            'This image documents the field procedure. '
                                            'It does not establish chemical identity. '
                                            'Laboratory confirmation is required.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 1.5,
                                              color: AppColors
                                                  .textOnDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  const Divider(
                                    color: AppColors.glassBorder,
                                  ),

                                  const SizedBox(height: 8),

                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.pending_outlined,
                                        size: 18,
                                        color: AppColors
                                            .warningOnDark,
                                      ),

                                      SizedBox(width: 8),

                                      Expanded(
                                        child: Text(
                                          'Laboratory result: Pending',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight:
                                                FontWeight.w600,
                                            color: AppColors
                                                .warningOnDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Container(
                                    padding:
                                        const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius:
                                          BorderRadius.circular(
                                        8,
                                      ),
                                    ),
                                    child: const IntegrityBadge(
                                      status:
                                          IntegrityStatus.unknown,
                                      dense: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // CASE DETAILS

                            GlassCard(
                              borderRadius: 16,
                              padding:
                                  const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: [
                                  const _SectionHeading(
                                    icon: Icons.folder_outlined,
                                    title: 'CASE DETAILS',
                                  ),

                                  const SizedBox(height: 18),

                                  // CASE NUMBER

                                  TextFormField(
                                    controller:
                                        capture
                                            .caseNumberController,
                                    enabled: !_saving,
                                    cursorColor:
                                        AppColors.accent,
                                    style: const TextStyle(
                                      color:
                                          AppColors.textOnDark,
                                      fontSize: 14,
                                    ),
                                    decoration: _fieldDecoration(
                                      label: 'Case Number *',
                                      hint:
                                          'e.g. FIR-2026-00457',
                                      icon:
                                          Icons.numbers_rounded,
                                    ),
                                    validator:
                                        Validators.caseNumber,
                                  ),

                                  // CODE 128 BARCODE

                                  ValueListenableBuilder<
                                      TextEditingValue>(
                                    valueListenable:
                                        capture
                                            .caseNumberController,
                                    builder:
                                        (context, value, child) {
                                      final caseNumber =
                                          value.text.trim();

                                      if (caseNumber.length < 4) {
                                        return const SizedBox
                                            .shrink();
                                      }

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(
                                          top: 16,
                                        ),
                                        child: Container(
                                          padding:
                                              const EdgeInsets.all(
                                            16,
                                          ),
                                          decoration:
                                              BoxDecoration(
                                            color: AppColors
                                                .glassSurface,
                                            borderRadius:
                                                BorderRadius
                                                    .circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: AppColors
                                                  .glassGoldBorder,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              const Row(
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .confirmation_number_outlined,
                                                    size: 19,
                                                    color: AppColors
                                                        .accentLight,
                                                  ),

                                                  SizedBox(
                                                    width: 8,
                                                  ),

                                                  Expanded(
                                                    child: Text(
                                                      'CASE IDENTIFICATION BARCODE',
                                                      style:
                                                          TextStyle(
                                                        fontSize:
                                                            11,
                                                        fontWeight:
                                                            FontWeight
                                                                .w800,
                                                        letterSpacing:
                                                            0.7,
                                                        color: AppColors
                                                            .accentLight,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              const SizedBox(
                                                height: 16,
                                              ),

                                              // WHITE BACKGROUND
                                              // FOR BARCODE SCANNING

                                              Container(
                                                width:
                                                    double.infinity,
                                                padding:
                                                    const EdgeInsets
                                                        .all(16),
                                                decoration:
                                                    BoxDecoration(
                                                  color:
                                                      Colors.white,
                                                  borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                    10,
                                                  ),
                                                ),
                                                child: Column(
                                                  children: [
                                                    BarcodeWidget(
                                                      barcode:
                                                          Barcode
                                                              .code128(),
                                                      data:
                                                          caseNumber,
                                                      width: 240,
                                                      height: 86,
                                                      drawText:
                                                          false,
                                                      backgroundColor:
                                                          Colors
                                                              .white,
                                                      color:
                                                          Colors
                                                              .black,
                                                    ),

                                                    const SizedBox(
                                                      height: 10,
                                                    ),

                                                    SelectableText(
                                                      caseNumber,
                                                      textAlign:
                                                          TextAlign
                                                              .center,
                                                      style:
                                                          const TextStyle(
                                                        fontFamily:
                                                            'monospace',
                                                        fontSize:
                                                            15,
                                                        fontWeight:
                                                            FontWeight
                                                                .w700,
                                                        letterSpacing:
                                                            1,
                                                        color: AppColors
                                                            .primaryDark,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              const SizedBox(
                                                height: 12,
                                              ),

                                              const Text(
                                                'Scan to identify this evidence case',
                                                textAlign:
                                                    TextAlign
                                                        .center,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors
                                                      .textMutedOnDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  const SizedBox(height: 16),

                                  // GPS LOCATION

                                  TextFormField(
                                    controller:
                                        capture.locationController,
                                    enabled: !_saving,
                                    cursorColor:
                                        AppColors.accent,
                                    style: const TextStyle(
                                      color:
                                          AppColors.textOnDark,
                                      fontSize: 13,
                                    ),
                                    decoration: _fieldDecoration(
                                      label: 'Location',
                                      hint:
                                          'Auto-detecting GPS location...',
                                      icon:
                                          Icons.location_on_outlined,
                                    ).copyWith(
                                      suffixIcon:
                                          capture.isFetchingLocation
                                              ? const Padding(
                                                  padding:
                                                      EdgeInsets
                                                          .all(14),
                                                  child: SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth:
                                                          2,
                                                      color: AppColors
                                                          .accentLight,
                                                    ),
                                                  ),
                                                )
                                              : IconButton(
                                                  icon:
                                                      const Icon(
                                                    Icons
                                                        .my_location_rounded,
                                                    size: 20,
                                                    color: AppColors
                                                        .accentLight,
                                                  ),
                                                  tooltip:
                                                      'Re-detect current location',
                                                  onPressed:
                                                      _saving
                                                          ? null
                                                          : capture
                                                              .fetchCurrentLocation,
                                                ),

                                      helperText:
                                          capture.hasLocation
                                              ? 'GPS: ${capture.capturedLocation!.coordinatesLabel}'
                                                  '${capture.capturedLocation!.accuracyMeters != null ? ' (±${capture.capturedLocation!.accuracyMeters!.toStringAsFixed(0)}m)' : ''}'
                                              : (capture
                                                      .locationError ??
                                                  'Location is optional. You can enter it manually.'),

                                      helperMaxLines: 3,

                                      helperStyle: TextStyle(
                                        color:
                                            capture.locationError !=
                                                    null
                                                ? AppColors
                                                    .dangerOnDark
                                                : AppColors
                                                    .textMutedOnDark,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // FIELD NOTES

                                  TextFormField(
                                    controller:
                                        capture.notesController,
                                    enabled: !_saving,
                                    cursorColor:
                                        AppColors.accent,
                                    maxLines: 3,
                                    style: const TextStyle(
                                      color:
                                          AppColors.textOnDark,
                                      fontSize: 13,
                                    ),
                                    decoration: _fieldDecoration(
                                      label: 'Notes (optional)',
                                      hint:
                                          'Additional field observations...',
                                      icon: Icons.notes_rounded,
                                    ).copyWith(
                                      alignLabelWithHint: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // SHA-256 INTEGRITY

                            GlassCard(
                              borderRadius: 14,
                              padding:
                                  const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const _SectionHeading(
                                    icon:
                                        Icons.fingerprint_rounded,
                                    title: 'EVIDENCE INTEGRITY',
                                  ),

                                  const SizedBox(height: 14),

                                  const Text(
                                    'SHA-256 Image Hash',
                                    style: TextStyle(
                                      color:
                                          AppColors.textOnDark,
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight.w700,
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  Container(
                                    width: double.infinity,
                                    padding:
                                        const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.navyDeep,
                                      borderRadius:
                                          BorderRadius.circular(
                                        9,
                                      ),
                                      border: Border.all(
                                        color:
                                            AppColors.glassBorder,
                                      ),
                                    ),
                                    child: SelectableText(
                                      capture.sha256Hash ??
                                          'Hash unavailable',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                        height: 1.6,
                                        color:
                                            AppColors.accentLight,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  const Text(
                                    'The image hash can be used to detect changes to the captured photograph.',
                                    style: TextStyle(
                                      color: AppColors
                                          .textMutedOnDark,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // SAVE ERRORS

                            if (_saveError != null)
                              Card(
                                color: AppColors.surface,
                                child: InlineErrorBanner(
                                  message: _saveError!,
                                ),
                              ),

                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // BOTTOM SAVE PANEL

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
                      const Row(
                        children: [
                          Icon(
                            Icons.storage_outlined,
                            color: AppColors.accentLight,
                            size: 17,
                          ),

                          SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              'Evidence will be saved in this browser.',
                              style: TextStyle(
                                color:
                                    AppColors.textMutedOnDark,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      _SaveEvidenceButton(
                        saving: _saving,
                        onPressed: _save,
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
// SECTION HEADING
// ======================================================

class _SectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeading({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.accentLight,
          size: 20,
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.accentLight,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }
}

// ======================================================
// SAVE EVIDENCE BUTTON
// ======================================================

class _SaveEvidenceButton extends StatelessWidget {
  final bool saving;
  final VoidCallback onPressed;

  const _SaveEvidenceButton({
    required this.saving,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !saving,
      child: SizedBox(
        width: double.infinity,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient:
                  saving ? null : AppColors.goldGradient,
              color:
                  saving ? AppColors.glassSurface : null,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: saving
                    ? AppColors.glassBorder
                    : AppColors.accent,
              ),
            ),
            child: InkWell(
              onTap: saving ? null : onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 17,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    if (saving)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.accentLight,
                          strokeWidth: 2,
                        ),
                      )
                    else
                      const Icon(
                        Icons.save_outlined,
                        color: AppColors.primaryDark,
                        size: 22,
                      ),

                    const SizedBox(width: 10),

                    Flexible(
                      child: Text(
                        saving
                            ? 'Saving Evidence...'
                            : 'Save Evidence Record',
                        style: TextStyle(
                          color: saving
                              ? AppColors.textMutedOnDark
                              : AppColors.primaryDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

// ======================================================
// SUCCESS DIALOG
// ======================================================

class _SavedDialog extends StatelessWidget {
  final String caseNumber;

  const _SavedDialog({
    required this.caseNumber,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.primaryDark,
      surfaceTintColor: Colors.transparent,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(
          color: AppColors.glassBorder,
        ),
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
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
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.successOnDark,
              size: 48,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Evidence Saved',
            style: TextStyle(
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.glassGold,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.glassGoldBorder,
              ),
            ),
            child: SelectableText(
              caseNumber,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: AppColors.accentLight,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'The evidence record and its captured image have been saved in this browser. '
            'Laboratory confirmation is still pending.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMutedOnDark,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),

      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.primaryDark,
              padding: const EdgeInsets.symmetric(
                vertical: 15,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'Back to Dashboard',
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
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
