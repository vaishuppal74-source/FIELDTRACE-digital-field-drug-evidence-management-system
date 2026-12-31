import 'package:material_ui/material_ui.dart';
import '../../domain/enums/analysis_result.dart';

/// Displays the AI analysis outcome (Positive / Negative / Inconclusive).
class ResultBadge extends StatelessWidget {
  final AnalysisResult result;
  final bool dense;

  const ResultBadge({super.key, required this.result, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final color = result.color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 12,
        vertical: dense ? 4 : 7,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(result.icon, size: dense ? 13 : 15, color: Colors.white),
          SizedBox(width: dense ? 4 : 6),
          Text(
            result.label.toUpperCase(),
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: dense ? 10.5 : 12,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
