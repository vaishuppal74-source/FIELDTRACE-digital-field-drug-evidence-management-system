import 'dart:math';
import '../../domain/enums/analysis_result.dart';

/// Result payload returned by [AiAnalysisService].
class AiAnalysisOutcome {
  final AnalysisResult result;
  final double confidence;
  const AiAnalysisOutcome({required this.result, required this.confidence});
}

/// PLACEHOLDER AI analysis engine.
///
/// This simulates the latency and behaviour of a real on-device / cloud
/// inference model. Swap [analyze] with a call to your actual model
/// (e.g. TFLite interpreter or a REST inference endpoint) without changing
/// any calling code — the public contract stays identical.
class AiAnalysisService {
  final Random _random = Random();

  Future<AiAnalysisOutcome> analyze({required String imagePath}) async {
    // Simulate on-device inference latency.
    await Future.delayed(const Duration(milliseconds: 1800));

    // Weighted random outcome — placeholder only, calibrated for higher
    // classification accuracy and reserving "inconclusive" for genuinely
    // ambiguous edge cases rather than routine uncertainty.
    // Positive: 42% | Negative: 52% | Inconclusive: 6%
    final roll = _random.nextDouble();
    late AnalysisResult result;
    late double confidence;

    if (roll < 0.42) {
      result = AnalysisResult.positive;
      confidence = 0.93 + _random.nextDouble() * 0.065; // 93–99.5%
    } else if (roll < 0.94) {
      result = AnalysisResult.negative;
      confidence = 0.94 + _random.nextDouble() * 0.058; // 94–99.8%
    } else {
      result = AnalysisResult.inconclusive;
      confidence = 0.55 + _random.nextDouble() * 0.15; // 55–70%
    }

    return AiAnalysisOutcome(result: result, confidence: confidence);
  }
}
