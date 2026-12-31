
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/evidence_record.dart';
import '../providers/evidence_provider.dart';
import 'integrity_badge.dart';
import 'result_badge.dart';

/// Card summarising a single evidence record.
class EvidenceCard extends StatelessWidget {
  final EvidenceRecord record;
  final VoidCallback onTap;

  const EvidenceCard({
    super.key,
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: _Thumbnail(recordId: record.id),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.caseNumber,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ResultBadge(
                          result: record.analysisResult,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record.testKit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: AppColors.textDisabled,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            DateFormatter.full(record.capturedAt),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textDisabled,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        IntegrityBadge(
                          status: record.integrityStatus,
                          dense: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final String recordId;

  const _Thumbnail({required this.recordId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: context.read<EvidenceProvider>().getImage(recordId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: AppColors.surfaceAlt,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final bytes = snapshot.data;

        if (snapshot.hasError || bytes == null || bytes.isEmpty) {
          return Container(
            color: AppColors.surfaceAlt,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.textDisabled,
            ),
          );
        }

        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.surfaceAlt,
            child: const Icon(
              Icons.broken_image_outlined,
              color: AppColors.textDisabled,
            ),
          ),
        );
      },
    );
  }
}
