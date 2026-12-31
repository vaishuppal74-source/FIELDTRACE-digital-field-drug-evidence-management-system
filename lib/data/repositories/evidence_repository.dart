
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';

import '../../domain/entities/evidence_record.dart';
import '../../domain/entities/test_kit.dart';
import '../../domain/enums/analysis_result.dart';
import '../../domain/enums/integrity_status.dart';
import '../database/app_database.dart';

abstract class EvidenceRepository {
  Future<List<EvidenceRecord>> getAll();

  Future<void> add(
    EvidenceRecord record, {
    required Uint8List imageBytes,
  });

  Future<Uint8List?> getImage(String id);

  Future<void> delete(
    String id, {
    required String deletedById,
    required String deletedByName,
    required String deletedByBadge,
    required String reason,
  });

  Future<List<Map<String, Object?>>> getDeletedAll();

  Future<Uint8List?> getDeletedImage(String id);

  Future<void> updateIntegrity(
    String id,
    EvidenceRecord updated,
  );
}

class SembastEvidenceRepository implements EvidenceRepository {
  final AppDatabase _appDatabase;

  SembastEvidenceRepository({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  static final StoreRef<String, Map<String, Object?>> _records =
      StoreRef<String, Map<String, Object?>>('evidence_records');

  static final StoreRef<String, String> _images =
      StoreRef<String, String>('evidence_images');

  // Permanent archive stores.
  static final StoreRef<String, Map<String, Object?>> _deletedRecords =
      StoreRef<String, Map<String, Object?>>('deleted_evidence_records');

  static final StoreRef<String, String> _deletedImages =
      StoreRef<String, String>('deleted_evidence_images');

  @override
  Future<List<EvidenceRecord>> getAll() async {
    final db = await _appDatabase.database;

    final snapshots = await _records.find(
      db,
      finder: Finder(
        sortOrders: [SortOrder('captured_at', false)],
      ),
    );

    return snapshots.map((snapshot) => _fromMap(snapshot.value)).toList();
  }

  @override
  Future<void> add(
    EvidenceRecord record, {
    required Uint8List imageBytes,
  }) async {
    final db = await _appDatabase.database;
    final encodedImage = base64Encode(imageBytes);

    await db.transaction((transaction) async {
      await _records.record(record.id).put(
        transaction,
        _toMap(record),
      );

      await _images.record(record.id).put(
        transaction,
        encodedImage,
      );
    });
  }

  @override
  Future<Uint8List?> getImage(String id) async {
    final db = await _appDatabase.database;
    final encodedImage = await _images.record(id).get(db);

    if (encodedImage == null) return null;

    return Uint8List.fromList(base64Decode(encodedImage));
  }

  @override
  Future<void> delete(
    String id, {
    required String deletedById,
    required String deletedByName,
    required String deletedByBadge,
    required String reason,
  }) async {
    final db = await _appDatabase.database;

    await db.transaction((transaction) async {
      final originalRecord = await _records.record(id).get(transaction);
      final originalImage = await _images.record(id).get(transaction);

      if (originalRecord == null) {
        throw StateError('Evidence record not found.');
      }

      if (originalImage == null) {
        throw StateError('Original evidence image not found. Archive cancelled.');
      }

      // Preserve every original evidence field and add deletion metadata.
      final archivedRecord = <String, Object?>{
        ...originalRecord,
        'deleted_at': DateTime.now().toIso8601String(),
        'deleted_by_id': deletedById,
        'deleted_by_name': deletedByName,
        'deleted_by_badge': deletedByBadge,
        'deletion_reason': reason,
      };

      // Archive record and image first, in the same transaction.
      await _deletedRecords.record(id).put(
        transaction,
        archivedRecord,
      );

      await _deletedImages.record(id).put(
        transaction,
        originalImage,
      );

      // Remove from active evidence only after archiving.
      await _records.record(id).delete(transaction);
      await _images.record(id).delete(transaction);
    });
  }

  @override
  Future<List<Map<String, Object?>>> getDeletedAll() async {
    final db = await _appDatabase.database;

    final snapshots = await _deletedRecords.find(
      db,
      finder: Finder(
        sortOrders: [SortOrder('deleted_at', false)],
      ),
    );

    return snapshots.map((snapshot) => snapshot.value).toList();
  }

  @override
  Future<Uint8List?> getDeletedImage(String id) async {
    final db = await _appDatabase.database;

    final encodedImage = await _deletedImages.record(id).get(db);

    if (encodedImage == null) return null;

    return Uint8List.fromList(base64Decode(encodedImage));
  }

  @override
  Future<void> updateIntegrity(
    String id,
    EvidenceRecord updated,
  ) async {
    final db = await _appDatabase.database;

    await _records.record(id).update(
      db,
      {'integrity_status': updated.integrityStatus.name},
    );
  }

  Map<String, Object?> _toMap(EvidenceRecord record) => {
        'id': record.id,
        'case_number': record.caseNumber,
        'officer_id': record.officerId,
        'officer_name': record.officerName,
        'test_kit_id': record.testKit.id,
        'test_kit_name': record.testKit.name,
        'test_kit_category': record.testKit.category,
        'test_kit_description': record.testKit.description,
        'image_path': record.id,
        'captured_at': record.capturedAt.toIso8601String(),
        'analysis_result': record.analysisResult.name,
        'confidence': record.confidence,
        'sha256_hash': record.sha256Hash,
        'hash_salt': record.hashSalt,
        'location': record.location,
        'latitude': record.latitude,
        'longitude': record.longitude,
        'location_accuracy': record.locationAccuracyMeters,
        'notes': record.notes,
        'integrity_status': record.integrityStatus.name,
      };

  EvidenceRecord _fromMap(Map<String, Object?> map) {
    final kitId = map['test_kit_id'] as String;

    final matchingKits =
        TestKitCatalogue.kits.where((kit) => kit.id == kitId);

    final testKit = matchingKits.isNotEmpty
        ? matchingKits.first
        : TestKit(
            id: kitId,
            name: map['test_kit_name'] as String,
            category: map['test_kit_category'] as String,
            description: map['test_kit_description'] as String,
            icon: const IconData(0xe000, fontFamily: 'MaterialIcons'),
          );

    return EvidenceRecord(
      id: map['id'] as String,
      caseNumber: map['case_number'] as String,
      officerId: map['officer_id'] as String,
      officerName: map['officer_name'] as String,
      testKit: testKit,
      imagePath: map['id'] as String,
      capturedAt: DateTime.parse(map['captured_at'] as String),
      analysisResult:
          AnalysisResult.values.byName(map['analysis_result'] as String),
      confidence: (map['confidence'] as num).toDouble(),
      sha256Hash: map['sha256_hash'] as String,
      hashSalt: map['hash_salt'] as String,
      location: map['location'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      locationAccuracyMeters:
          (map['location_accuracy'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      integrityStatus: IntegrityStatus.values
          .byName(map['integrity_status'] as String),
    );
  }
}
