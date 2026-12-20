import 'package:intl/intl.dart';

// Friendly dates for the whole app, so every screen writes them the same way.
// `now` is a parameter only so the tests can use a fixed day.

/// "Today", "Tomorrow", "In 5 days", "Yesterday" or "3 days ago".
///
/// It counts calendar days, not hours: a task due at 08:00 tomorrow is
/// "Tomorrow" even when it is only 10 hours away.
String formatRelativeDay(DateTime date, {DateTime? now}) {
  final days = _dayOnly(date)
      .difference(_dayOnly(now ?? DateTime.now()))
      .inDays;

  return switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    -1 => 'Yesterday',
    > 1 => 'In $days days',
    _ => '${-days} days ago',
  };
}

/// "Wed, 16 Dec 2026"
String formatDate(DateTime date) => DateFormat('EEE, d MMM y').format(date);

/// "10:00" (24-hour clock)
String formatTime(DateTime date) => DateFormat('HH:mm').format(date);

/// "Wed, 16 Dec 2026 · 10:00"
String formatDateTime(DateTime date) =>
    '${formatDate(date)} · ${formatTime(date)}';

/// Midnight of the same calendar day. UTC is used so a summer-time change
/// between two dates cannot turn a full day into 23 hours.
DateTime _dayOnly(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);
