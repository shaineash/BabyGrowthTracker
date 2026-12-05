/// Small date helpers.
class DateHelpers {
  DateHelpers._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  /// e.g. "Apr 10, 2027"
  static String format(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// e.g. "NOV"
  static String monthShort(DateTime d) => _months[d.month - 1].toUpperCase();

  /// "Just now", "5m ago", "3h ago", "2d ago", or a date.
  static String timeAgo(DateTime t, [DateTime? now]) {
    final d = (now ?? DateTime.now()).difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    if (d.inDays < 7) return '${d.inDays}d ago';
    return format(t);
  }

  /// Morning / afternoon / evening greeting.
  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  static int trimester(int week) => week <= 13 ? 1 : (week <= 27 ? 2 : 3);

  static String trimesterLabel(int week) =>
      '${const ['First', 'Second', 'Third'][trimester(week) - 1]} trimester';

  /// Pregnancy week calculated from an expected due date (40 weeks total).
  static int weekFromDueDate(DateTime due, [DateTime? now]) {
    final daysLeft = due.difference(now ?? DateTime.now()).inDays;
    return (40 - (daysLeft / 7).ceil()).clamp(1, 40);
  }

  /// Pregnancy week calculated from the last menstrual period.
  static int weekFromLmp(DateTime lmp, [DateTime? now]) {
    final days = (now ?? DateTime.now()).difference(lmp).inDays;
    return ((days / 7).floor() + 1).clamp(1, 40);
  }

  /// Due date estimated from the current pregnancy week.
  static DateTime dueDateFromWeek(int week, [DateTime? now]) =>
      (now ?? DateTime.now()).add(Duration(days: (40 - week) * 7));

  /// "3 months", "1 year 2 months", etc.
  static String ageLabel(DateTime birth, [DateTime? now]) {
    final n = now ?? DateTime.now();
    var months = (n.year - birth.year) * 12 + n.month - birth.month;
    if (n.day < birth.day) months--;
    if (months < 1) {
      final weeks = n.difference(birth).inDays ~/ 7;
      return weeks <= 1 ? 'Newborn' : '$weeks weeks';
    }
    if (months < 12) return '$months month${months == 1 ? '' : 's'}';
    final y = months ~/ 12, m = months % 12;
    return '$y year${y == 1 ? '' : 's'}${m > 0 ? ' $m month${m == 1 ? '' : 's'}' : ''}';
  }

  /// Development stage index: 0 Infancy, 1 Toddler, 2 Early childhood.
  static int stageIndex(DateTime birth, [DateTime? now]) {
    final n = now ?? DateTime.now();
    final months = (n.year - birth.year) * 12 + n.month - birth.month;
    if (months < 12) return 0;
    if (months < 36) return 1;
    return 2;
  }
}
