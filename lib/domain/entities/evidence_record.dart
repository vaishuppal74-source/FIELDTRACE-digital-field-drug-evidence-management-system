import '../enums/analysis_result.dart';
import '../enums/integrity_status.dart';
import 'test_kit.dart';

/// A single, immutable field-evidence record.
///
/// Once created, the [sha256Hash] binds the record to the exact image bytes
/// captured at the time of the test — any later mismatch on re-verification
/// flips [integrityStatus] to [IntegrityStatus.compromised].
class EvidenceRecord {
  final String id;
  final String caseNumber;
  final String officerId;
  final String officerName;
  final TestKit testKit;
  final String imagePath;
  final DateTime capturedAt;
  final AnalysisResult analysisResult;
  final double confidence; // 0.0 - 1.0
  final String sha256Hash;
   final String hashSalt;

  /// Human-readable location label (street address when reverse geocoding
  /// succeeded, otherwise raw "lat, lng"). GPS-sourced — see [latitude]/
  /// [longitude] for the underlying coordinates.
  final String? location;

  /// Device GPS coordinates captured automatically at the moment the
  /// record was saved. Null only if location could not be acquired
  /// (permission denied, GPS off, or no fix within the timeout).
  final double? latitude;
  final double? longitude;

  /// GPS accuracy radius in meters at the time of the fix, for auditability.
  final double? locationAccuracyMeters;

  final String? notes;
  final IntegrityStatus integrityStatus;

  const EvidenceRecord({
    required this.id,
    required this.caseNumber,
    required this.officerId,
    required this.officerName,
    required this.testKit,
    required this.imagePath,
    required this.capturedAt,
    required this.analysisResult,
    required this.confidence,
    required this.sha256Hash,
    required this.hashSalt,
    required this.integrityStatus,
    this.location,
    this.latitude,
    this.longitude,
    this.locationAccuracyMeters,
    this.notes,
  });

  EvidenceRecord copyWith({
    IntegrityStatus? integrityStatus,
    String? imagePath,
  }) {
    return EvidenceRecord(
      id: id,
      caseNumber: caseNumber,
      officerId: officerId,
      officerName: officerName,
      testKit: testKit,
    imagePath: imagePath ?? this.imagePath,
      capturedAt: capturedAt,
      analysisResult: analysisResult,
      confidence: confidence,
      sha256Hash: sha256Hash,
      hashSalt: hashSalt,
      integrityStatus: integrityStatus ?? this.integrityStatus,
      location: location,
      latitude: latitude,
      longitude: longitude,
      locationAccuracyMeters: locationAccuracyMeters,
      notes: notes,
    );
  }

  /// Whether this record has a device-sourced GPS fix attached.
  bool get hasCoordinates => latitude != null && longitude != null;

  /// Short, human-friendly hash fragment for compact display in lists.
  String get shortHash =>
      sha256Hash.length > 16 ? '${sha256Hash.substring(0, 16)}…' : sha256Hash;
}
