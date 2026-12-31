import 'package:material_ui/material_ui.dart';
import '../../domain/enums/integrity_status.dart';

/// A compact, unmistakable badge communicating evidence integrity state —
/// used on record cards, the detail screen, and the summary screen.
class IntegrityBadge extends StatelessWidget {
  final IntegrityStatus status;
  final bool dense;

  const IntegrityBadge({super.key, required this.status, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 12,
        vertical: dense ? 4 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha:0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: dense ? 13 : 15, color: color),
          SizedBox(width: dense ? 4 : 6),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: dense ? 10.5 : 12,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
