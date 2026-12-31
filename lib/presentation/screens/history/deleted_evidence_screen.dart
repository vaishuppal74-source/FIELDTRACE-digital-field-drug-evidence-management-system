
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/evidence_provider.dart';

class DeletedEvidenceScreen extends StatefulWidget {
  const DeletedEvidenceScreen({super.key});

  @override
  State<DeletedEvidenceScreen> createState() =>
      _DeletedEvidenceScreenState();
}

class _DeletedEvidenceScreenState extends State<DeletedEvidenceScreen> {
  late Future<List<Map<String, Object?>>> _archiveFuture;

  @override
  void initState() {
    super.initState();
    _loadArchive();
  }

  void _loadArchive() {
    _archiveFuture =
        context.read<EvidenceProvider>().getDeletedRecords();
  }

  String _value(Map<String, Object?> record, String key) {
    return record[key]?.toString() ?? 'Not available';
  }

  String _formatDate(String? value) {
    if (value == null) return 'Not available';

    final date = DateTime.tryParse(value);
    if (date == null) return value;

    return DateFormatter.full(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Deleted Evidence Archive'),
      ),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _archiveFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load archived evidence.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final records = snapshot.data ?? [];

          if (records.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.archive_outlined,
                      size: 56,
                      color: AppColors.textDisabled,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No Archived Evidence',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Archived evidence records will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(_loadArchive);
              await _archiveFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 32,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Archived Records',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '${records.length}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.lock_outline,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Original evidence is retained in this local archive. '
                  'Archived records cannot be restored or permanently '
                  'deleted through this screen.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ...records.map(
                  (record) => _ArchivedEvidenceCard(
                    record: record,
                    formatDate: _formatDate,
                    value: _value,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ArchivedEvidenceCard extends StatelessWidget {
  final Map<String, Object?> record;
  final String Function(String?) formatDate;
  final String Function(Map<String, Object?>, String) value;

  const _ArchivedEvidenceCard({
    required this.record,
    required this.formatDate,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final id = value(record, 'id');
    final caseNumber = value(record, 'case_number');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: const Icon(
          Icons.archive_outlined,
          color: AppColors.textSecondary,
        ),
        title: Text(
          caseNumber,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          'Archived: ${formatDate(record['deleted_at']?.toString())}',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        children: [
          _ArchivedImage(evidenceId: id),
          const SizedBox(height: 16),
          _ArchiveInfo(
            label: 'Original Officer',
            value: value(record, 'officer_name'),
          ),
          _ArchiveInfo(
            label: 'Test Kit',
            value: value(record, 'test_kit_name'),
          ),
          _ArchiveInfo(
            label: 'Original Capture',
            value: formatDate(record['captured_at']?.toString()),
          ),
          _ArchiveInfo(
            label: 'Analysis Result',
            value: value(record, 'analysis_result'),
          ),
          _ArchiveInfo(
            label: 'SHA-256 Hash',
            value: value(record, 'sha256_hash'),
          ),
          _ArchiveInfo(
            label: 'Integrity Status',
            value: value(record, 'integrity_status'),
          ),
          const Divider(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'ARCHIVE AUDIT DETAILS',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: AppColors.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ArchiveInfo(
            label: 'Deleted By',
            value: value(record, 'deleted_by_name'),
          ),
          _ArchiveInfo(
            label: 'Officer ID',
            value: value(record, 'deleted_by_id'),
          ),
          _ArchiveInfo(
            label: 'Badge Number',
            value: value(record, 'deleted_by_badge'),
          ),
          _ArchiveInfo(
            label: 'Deletion Date',
            value: formatDate(record['deleted_at']?.toString()),
          ),
          _ArchiveInfo(
            label: 'Reason',
            value: value(record, 'deletion_reason'),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(
                Icons.lock_outline,
                size: 16,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Read-only archived record',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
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

class _ArchivedImage extends StatelessWidget {
  final String evidenceId;

  const _ArchivedImage({required this.evidenceId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: context
          .read<EvidenceProvider>()
          .getDeletedImage(evidenceId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 160,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final bytes = snapshot.data;

        if (bytes == null || bytes.isEmpty) {
          return Container(
            height: 160,
            color: AppColors.surfaceAlt,
            child: const Center(
              child: Text('Original image unavailable'),
            ),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            bytes,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}

class _ArchiveInfo extends StatelessWidget {
  final String label;
  final String value;

  const _ArchiveInfo({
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
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
