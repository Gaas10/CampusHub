import 'package:campushub/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A fixed "now": Tuesday 15 December 2026, 21:00.
  final now = DateTime(2026, 12, 15, 21, 0);

  test('formatRelativeDay counts calendar days', () {
    expect(
      formatRelativeDay(DateTime(2026, 12, 15, 23, 59), now: now),
      'Today',
    );
    expect(
      formatRelativeDay(DateTime(2026, 12, 16, 8, 0), now: now),
      'Tomorrow',
    );
    expect(formatRelativeDay(DateTime(2026, 12, 20), now: now), 'In 5 days');
    expect(formatRelativeDay(DateTime(2026, 12, 14), now: now), 'Yesterday');
    expect(formatRelativeDay(DateTime(2026, 12, 12), now: now), '3 days ago');
    // Across a month and a year.
    expect(formatRelativeDay(DateTime(2027, 1, 1), now: now), 'In 17 days');
  });

  test('formatDate, formatTime and formatDateTime', () {
    final date = DateTime(2026, 12, 16, 10, 0);

    expect(formatDate(date), 'Wed, 16 Dec 2026');
    expect(formatTime(date), '10:00');
    expect(formatDateTime(date), 'Wed, 16 Dec 2026 · 10:00');
  });
}
