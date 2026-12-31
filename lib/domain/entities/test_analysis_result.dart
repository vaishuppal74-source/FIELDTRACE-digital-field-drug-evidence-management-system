enum TestStatus { positive, negative, inconclusive }

class TestAnalysisResult {
  final TestStatus status;
  final double confidenceScore; // Range 0.0 to 1.0
  final String detectedSubstance;
  final String primaryColorHex;
  final double lightness; // L* channel in CIELAB
  final String? topLayerHex; // Used for biphase tests (e.g., NIK Kit G & E)
  final String? bottomLayerHex; // Used for biphase tests
  final String analysisSummary;
  final List<String> warnings;

  TestAnalysisResult({
    required this.status,
    required this.confidenceScore,
    required this.detectedSubstance,
    required this.primaryColorHex,
    required this.lightness,
    this.topLayerHex,
    this.bottomLayerHex,
    required this.analysisSummary,
    required this.warnings,
  });

  @override
  String toString() {
    return 'TestAnalysisResult(status: $status, confidence: ${(confidenceScore * 100).toStringAsFixed(1)}%, substance: $detectedSubstance)';
  }
}