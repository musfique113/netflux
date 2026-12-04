const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String relativeDate(DateTime date) {
  final DateTime local = date.isUtc ? date.toLocal() : date;
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime thatDay = DateTime(local.year, local.month, local.day);
  final int daysAgo = today.difference(thatDay).inDays;
  if (daysAgo <= 0) {
    return 'Today';
  }
  if (daysAgo == 1) {
    return 'Yesterday';
  }
  return '${_months[local.month - 1]} ${local.day}, ${local.year}';
}

String formatCalendarDate(DateTime date) {
  final DateTime local = date.isUtc ? date.toLocal() : date;
  return '${_months[local.month - 1]} ${local.day}, ${local.year}';
}

String formatUpcomingDate(String? isoDate, {DateTime? now}) {
  if (isoDate == null || isoDate.trim().isEmpty) {
    return 'Date unknown';
  }
  final DateTime? parsed = DateTime.tryParse(isoDate.trim());
  if (parsed == null) {
    return 'Date unknown';
  }
  final DateTime local = parsed.isUtc ? parsed.toLocal() : parsed;
  final DateTime ref = now ?? DateTime.now();
  final DateTime today = DateTime(ref.year, ref.month, ref.day);
  final DateTime target = DateTime(local.year, local.month, local.day);
  final int diff = target.difference(today).inDays;
  if (diff == 0) {
    return 'Today · ${formatCalendarDate(local)}';
  }
  if (diff == 1) {
    return 'Tomorrow · ${formatCalendarDate(local)}';
  }
  if (diff > 1 && diff <= 7) {
    return 'In $diff days · ${formatCalendarDate(local)}';
  }
  return formatCalendarDate(local);
}
