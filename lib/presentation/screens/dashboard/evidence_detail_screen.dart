


import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/evidence_record.dart';
import '../../../domain/enums/integrity_status.dart';
import '../../providers/evidence_provider.dart';
import '../../widgets/integrity_badge.dart';
import '../../widgets/result_badge.dart';

class EvidenceDetailScreen extends StatefulWidget {
  final EvidenceRecord record;

  const EvidenceDetailScreen({super.key, required this.record});

  @override
  State<EvidenceDetailScreen> createState() =>
      _EvidenceDetailScreenState();
}

class _EvidenceDetailScreenState extends State<EvidenceDetailScreen> {
  late EvidenceRecord _record;
  bool _verifying = false;
  late Future<Uint8List?> _imageFuture;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _imageFuture =
        context.read<EvidenceProvider>().getImage(_record.id);
  }

  Future<void> _verify() async {
    setState(() => _verifying = true);

    try {
      final updated =
          await context.read<EvidenceProvider>().verifyIntegrity(_record);

      if (!mounted) return;

      setState(() {
        _record = updated;
        _verifying = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _record.integrityStatus == IntegrityStatus.verified
                ? 'Integrity check passed — evidence unaltered.'
                : 'Integrity check failed — evidence may be compromised.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _verifying = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Integrity check failed: $e')),
      );
    }
  }

  void _copyHash() {
    Clipboard.setData(ClipboardData(text: _record.sha256Hash));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SHA-256 hash copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _record;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Evidence Record')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: FutureBuilder<Uint8List?>(
                future: _imageFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final bytes = snapshot.data;

                  if (bytes == null || bytes.isEmpty) {
                    return Container(
                      color: AppColors.surfaceAlt,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: AppColors.textDisabled,
                          size: 40,
                        ),
                      ),
                    );
                  }

                  return Image.memory(bytes, fit: BoxFit.cover);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Text(
                  r.caseNumber,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              ResultBadge(result: r.analysisResult),
            ],
          ),
          const SizedBox(height: 6),

          Text(
            r.testKit.name,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 16),

          if (r.caseNumber.trim().isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'CASE IDENTIFICATION BARCODE',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    BarcodeWidget(
                      barcode: Barcode.code128(),
                      data: r.caseNumber,
                      width: 280,
                      height: 90,
                      drawText: false,
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      r.caseNumber,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Code 128 • Generated from the saved case number',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Field Evidence Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _InfoRow(
                    label: 'Result',
                    value: r.analysisResult.label,
                  ),
                  _InfoRow(
                    label: 'Confidence',
                    value:
                        '${(r.confidence * 100).toStringAsFixed(1)}%',
                  ),
                  _InfoRow(
                    label: 'Interpretation',
                    value: r.analysisResult.description,
                  ),

                  const Divider(height: 24),

                  const Text(
                    'Chain of Custody',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _InfoRow(
                    label: 'Officer',
                    value: r.officerName,
                  ),
                  _InfoRow(
                    label: 'Test Kit Category',
                    value: r.testKit.category,
                  ),
                  _InfoRow(
                    label: 'Captured At',
                    value: DateFormatter.full(r.capturedAt),
                  ),

                  if (r.location != null)
                    _InfoRow(
                      label: 'Location',
                      value: r.location!,
                    ),

                  if (r.hasCoordinates)
                    _InfoRow(
                      label: 'GPS Coordinates',
                      value:
                          '${r.latitude!.toStringAsFixed(6)}, '
                          '${r.longitude!.toStringAsFixed(6)}'
                          '${r.locationAccuracyMeters != null ? ' (±${r.locationAccuracyMeters!.toStringAsFixed(0)}m)' : ''}',
                    ),

                  if (r.notes != null)
                    _InfoRow(
                      label: 'Notes',
                      value: r.notes!,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Digital Integrity',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      IntegrityBadge(status: r.integrityStatus),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'SHA-256 HASH',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDisabled,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 6),

                  GestureDetector(
                    onTap: _copyHash,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.sha256Hash,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.copy_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _verifying ? null : _verify,
                      icon: _verifying
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.fact_check_outlined,
                              size: 18,
                            ),
                      label: Text(
                        _verifying
                            ? 'Verifying…'
                            : 'Re-verify Integrity Now',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
