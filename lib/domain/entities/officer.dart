/// A field officer authenticated to use the application.
class Officer {
  final String id;
  final String badgeNumber;
  final String fullName;
  final String rank;
  final String department;

  const Officer({
    required this.id,
    required this.badgeNumber,
    required this.fullName,
    required this.rank,
    required this.department,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
