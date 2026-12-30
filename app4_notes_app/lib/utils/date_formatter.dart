/// "Today, 14:05", "Yesterday, 09:30" or "3 Dec 2026, 18:00".
String formatTimestamp(DateTime date, {DateTime? now}) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final current = now ?? DateTime.now();
  // UTC dates make every day exactly 24 hours long.
  final days = DateTime.utc(current.year, current.month, current.day)
      .difference(DateTime.utc(date.year, date.month, date.day))
      .inDays;
  final time = '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';

  if (days == 0) return 'Today, $time';
  if (days == 1) return 'Yesterday, $time';
  return '${date.day} ${months[date.month - 1]} ${date.year}, $time';
}
