
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/repositories/evidence_repository.dart';
import '../../data/services/hash_service.dart';
import '../../domain/entities/evidence_record.dart';
import '../../domain/entities/officer.dart';
import '../../domain/enums/analysis_result.dart';
import '../../domain/enums/integrity_status.dart';

enum LoadStatus { idle, loading, loaded, error }

class EvidenceProvider extends ChangeNotifier {
  final EvidenceRepository _repository;
  final HashService _hashService;

  EvidenceProvider({
    EvidenceRepository? repository,
    HashService? hashService,
  })  : _repository = repository ?? SembastEvidenceRepository(),
        _hashService = hashService ?? HashService();

  LoadStatus status = LoadStatus.idle;
  String? errorMessage;
  List<EvidenceRecord> _records = [];

  String searchQuery = '';
  AnalysisResult? resultFilter;
  String? kitCategoryFilter;

  List<EvidenceRecord> get records => _records;

  List<EvidenceRecord> get filteredRecords {
    return _records.where((r) {
      final query = searchQuery.trim().toLowerCase();

      final matchesQuery = query.isEmpty ||
          r.caseNumber.toLowerCase().contains(query) ||
          r.testKit.name.toLowerCase().contains(query) ||
          r.officerName.toLowerCase().contains(query) ||
          r.sha256Hash.toLowerCase().contains(query);

      final matchesResult =
          resultFilter == null || r.analysisResult == resultFilter;

      final matchesCategory = kitCategoryFilter == null ||
          r.testKit.category == kitCategoryFilter;

      return matchesQuery && matchesResult && matchesCategory;
    }).toList();
  }

  int get totalCount => _records.length;

  int get positiveCount =>
      _records.where((r) => r.analysisResult == AnalysisResult.positive).length;

  int get todayCount => _records.where((r) {
        final now = DateTime.now();
        return r.capturedAt.year == now.year &&
            r.capturedAt.month == now.month &&
            r.capturedAt.day == now.day;
      }).length;

  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      _records = await _repository.getAll();
      status = LoadStatus.loaded;
    } catch (_) {
      status = LoadStatus.error;
      errorMessage = 'Could not load evidence history.';
    }

    notifyListeners();
  }

  Future<void> addRecord(
    EvidenceRecord record, {
    required Uint8List imageBytes,
  }) async {
    await _repository.add(record, imageBytes: imageBytes);
    await load();
  }

  Future<Uint8List?> getImage(String id) {
    return _repository.getImage(id);
  }

  // Archive evidence instead of permanently deleting it.
  Future<void> deleteRecord(
    String id, {
    required Officer deletedBy,
    required String reason,
  }) async {
    await _repository.delete(
      id,
      deletedById: deletedBy.id,
      deletedByName: deletedBy.fullName,
      deletedByBadge: deletedBy.badgeNumber,
      reason: reason,
    );

    await load();
  }

  Future<List<Map<String, Object?>>> getDeletedRecords() {
    return _repository.getDeletedAll();
  }

  Future<Uint8List?> getDeletedImage(String id) {
    return _repository.getDeletedImage(id);
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setResultFilter(AnalysisResult? result) {
    resultFilter = result;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    kitCategoryFilter = category;
    notifyListeners();
  }

  void clearFilters() {
    searchQuery = '';
    resultFilter = null;
    kitCategoryFilter = null;
    notifyListeners();
  }

  Future<EvidenceRecord> verifyIntegrity(EvidenceRecord record) async {
    IntegrityStatus newStatus;

    try {
      final bytes = await _repository.getImage(record.id);

      if (bytes == null || bytes.isEmpty) {
        newStatus = IntegrityStatus.compromised;
      } else {
        final matches = _hashService.verify(
          bytes: bytes,
          salt: record.hashSalt,
          expectedHash: record.sha256Hash,
        );

        newStatus = matches
            ? IntegrityStatus.verified
            : IntegrityStatus.compromised;
      }
    } catch (_) {
      newStatus = IntegrityStatus.compromised;
    }

    final updated = record.copyWith(integrityStatus: newStatus);

    await _repository.updateIntegrity(record.id, updated);
    await load();

    return updated;
  }
}
