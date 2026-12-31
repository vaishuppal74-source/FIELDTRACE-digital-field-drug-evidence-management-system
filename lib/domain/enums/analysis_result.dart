import 'package:material_ui/material_ui.dart';

enum AnalysisResult {
  positive,
  negative,
  inconclusive;

  String get label {
    switch (this) {
      case AnalysisResult.positive:
        return 'POSITIVE';
      case AnalysisResult.negative:
        return 'NEGATIVE';
      case AnalysisResult.inconclusive:
        return 'INCONCLUSIVE';
    }
  }

  String get description {
    switch (this) {
      case AnalysisResult.positive:
        return 'Colorimetric reaction detected matching target substance benchmark.';
      case AnalysisResult.negative:
        return 'No characteristic reaction observed for the targeted substance.';
      case AnalysisResult.inconclusive:
        return 'Reaction spectrum unclear or outside standard benchmark thresholds.';
    }
  }

  Color get color {
    switch (this) {
      case AnalysisResult.positive:
        return Colors.green.shade700;
      case AnalysisResult.negative:
        return Colors.red.shade700;
      case AnalysisResult.inconclusive:
        return Colors.orange.shade800;
    }
  }

  IconData get icon {
    switch (this) {
      case AnalysisResult.positive:
        return Icons.check_circle_rounded;
      case AnalysisResult.negative:
        return Icons.cancel_rounded;
      case AnalysisResult.inconclusive:
        return Icons.help_rounded;
    }
  }
}
