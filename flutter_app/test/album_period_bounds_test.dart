import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personas_flutter/album_period.dart';

void main() {
  final cases = <(String, DateTime, DateTime, DateTime)>[
    ('7', DateTime(2026, 1, 3), DateTime(2025, 12, 28), DateTime(2026, 1, 4)),
    ('30', DateTime(2026, 1, 3), DateTime(2025, 12, 5), DateTime(2026, 1, 4)),
    ('7', DateTime(2024, 3, 1), DateTime(2024, 2, 24), DateTime(2024, 3, 2)),
    ('3', DateTime(2024, 5, 31), DateTime(2024, 2, 29), DateTime(2024, 6, 1)),
    ('3', DateTime(2025, 5, 31), DateTime(2025, 2, 28), DateTime(2025, 6, 1)),
    ('6', DateTime(2024, 8, 31), DateTime(2024, 2, 29), DateTime(2024, 9, 1)),
    ('6', DateTime(2026, 1, 31), DateTime(2025, 7, 31), DateTime(2026, 2, 1)),
    ('current', DateTime(2026, 12, 31, 23, 59), DateTime(2026), DateTime(2027)),
  ];
  for (final (period, now, start, end) in cases) {
    test('$period at $now includes start and excludes following day', () {
      final bounds = albumPeriodBounds(period, now)!;
      expect(bounds.start, start);
      expect(bounds.end, end);
    });
  }
  test('year and month include entire selected periods', () {
    final now = DateTime(2026, 12);
    final year = albumPeriodBounds('year', now, date: DateTime(2024, 8, 15))!;
    expect(year.start, DateTime(2024));
    expect(year.end, DateTime(2025));
    final leapMonth = albumPeriodBounds(
      'month',
      now,
      date: DateTime(2024, 2, 15),
    )!;
    expect(leapMonth.start, DateTime(2024, 2));
    expect(leapMonth.end, DateTime(2024, 3));
    final december = albumPeriodBounds(
      'month',
      now,
      date: DateTime(2025, 12, 15),
    )!;
    expect(december.end, DateTime(2026));
  });
  test('custom includes both final day and single-day ranges', () {
    for (final end in [DateTime(2024, 2, 28), DateTime(2024, 2, 29)]) {
      final bounds = albumPeriodBounds(
        'custom',
        DateTime(2026),
        range: DateTimeRange(start: DateTime(2024, 2, 28), end: end),
      )!;
      expect(bounds.start, DateTime(2024, 2, 28));
      expect(bounds.end, DateTime(end.year, end.month, end.day + 1));
    }
  });
  test('all removes date bounds', () {
    expect(albumPeriodBounds('all', DateTime(2026)), isNull);
  });
}
