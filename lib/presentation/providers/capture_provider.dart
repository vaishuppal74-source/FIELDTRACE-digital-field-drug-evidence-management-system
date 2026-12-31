
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../data/services/hash_service.dart';
import '../../data/services/location_service.dart';
import '../../domain/entities/evidence_record.dart';
import '../../domain/entities/officer.dart';
import '../../domain/entities/test_kit.dart';
import '../../domain/enums/analysis_result.dart';
import '../../domain/enums/integrity_status.dart';

enum CaptureStage { selectKit, capturePhoto, analyzing, review }

class CaptureProvider extends ChangeNotifier {
  final HashService _hashService;
  final LocationService _locationService;
  final _uuid = const Uuid();

  CaptureProvider({
    HashService? hashService,
    LocationService? locationService,
  })  : _hashService = hashService ?? HashService(),
        _locationService = locationService ?? LocationService();

  TestKit? selectedKit;

  // Browser-compatible image storage.
  Uint8List? capturedImageBytes;

  bool isAnalyzing = false;

  // Retained temporarily for compatibility with existing screens.
  // These are NOT AI drug-identification results.
  AnalysisResult? analysisResult;
  double? confidence;

  String? sha256Hash;
  String? hashSalt;
  DateTime? capturedAt;
  String? errorMessage;
  String evidenceId = '';

  bool isFetchingLocation = false;
  CapturedLocation? capturedLocation;
  String? locationError;

  bool get hasLocation => capturedLocation != null;
  bool get hasResult => sha256Hash != null;
  bool get canProceedFromKitSelection => selectedKit != null;
  bool get canProceedFromPhoto => capturedImageBytes != null;

  final caseNumberController = TextEditingController();
  final locationController = TextEditingController();
  final notesController = TextEditingController();

  void selectKit(TestKit kit) {
    selectedKit = kit;
    notifyListeners();
  }

  void setImageBytes(Uint8List bytes) {
    capturedImageBytes = bytes;
    analysisResult = null;
    confidence = null;
    sha256Hash = null;
    hashSalt = null;
    capturedAt = null;
    errorMessage = null;
    evidenceId = '';
    notifyListeners();
  }

  void clearImage() {
    capturedImageBytes = null;
    analysisResult = null;
    confidence = null;
    sha256Hash = null;
    hashSalt = null;
    capturedAt = null;
    evidenceId = '';
    errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchCurrentLocation() async {
    isFetchingLocation = true;
    locationError = null;
    notifyListeners();

    try {
      final result = await _locationService.getCurrentLocation();
      capturedLocation = result;
      locationController.text = result.displayLabel;
    } on LocationCaptureException catch (e) {
      capturedLocation = null;
      locationError = e.message;
    } catch (_) {
      capturedLocation = null;
      locationError = 'Could not determine current location.';
    } finally {
      isFetchingLocation = false;
      notifyListeners();
    }
  }

  /// Prepares the captured evidence and computes its SHA-256 hash.
  /// This does not identify substances or generate a test result.
  Future<void> prepareEvidence() async {
    if (capturedImageBytes == null || selectedKit == null) {
      errorMessage = 'Select a test kit and capture a photo first.';
      notifyListeners();
      return;
    }

    isAnalyzing = true;
    errorMessage = null;
    notifyListeners();

    try {
      evidenceId = _uuid.v4();

      final timestamp = DateTime.now();
      final salt = '$evidenceId-${timestamp.toIso8601String()}';

      final hash = _hashService.computeHash(
        bytes: capturedImageBytes!,
        salt: salt,
      );

      sha256Hash = hash;
      hashSalt = salt;
      capturedAt = timestamp;

      isAnalyzing = false;
      notifyListeners();
    } catch (_) {
      isAnalyzing = false;
      errorMessage = 'Could not prepare evidence. Please try again.';
      notifyListeners();
    }
  }

  // Temporary compatibility wrapper for screens that still call runAnalysis().
  // It only prepares evidence; it does not perform AI analysis.
  Future<void> runAnalysis() => prepareEvidence();

  EvidenceRecord? buildRecord(Officer officer) {
    if (selectedKit == null ||
        capturedImageBytes == null ||
        sha256Hash == null ||
        hashSalt == null ||
        capturedAt == null) {
      return null;
    }

    return EvidenceRecord(
      id: evidenceId,
      caseNumber: caseNumberController.text.trim(),
      officerId: officer.id,
      officerName: officer.fullName,
      testKit: selectedKit!,
      imagePath: '',
      capturedAt: capturedAt!,
      analysisResult: AnalysisResult.inconclusive,
      confidence: 0,
      sha256Hash: sha256Hash!,
      hashSalt: hashSalt!,
      integrityStatus: IntegrityStatus.unknown,
      location: locationController.text.trim().isEmpty
          ? null
          : locationController.text.trim(),
      latitude: capturedLocation?.latitude,
      longitude: capturedLocation?.longitude,
      locationAccuracyMeters: capturedLocation?.accuracyMeters,
      notes: notesController.text.trim().isEmpty
          ? null
          : notesController.text.trim(),
    );
  }

  void reset() {
    selectedKit = null;
    capturedImageBytes = null;
    isAnalyzing = false;
    analysisResult = null;
    confidence = null;
    sha256Hash = null;
    hashSalt = null;
    capturedAt = null;
    errorMessage = null;
    evidenceId = '';
    isFetchingLocation = false;
    capturedLocation = null;
    locationError = null;

    caseNumberController.clear();
    locationController.clear();
    notesController.clear();

    notifyListeners();
  }

  @override
  void dispose() {
    caseNumberController.dispose();
    locationController.dispose();
    notesController.dispose();
    super.dispose();
  }
}
