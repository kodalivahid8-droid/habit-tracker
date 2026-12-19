const List<String> weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

class Habit {
  const Habit({
    this.id,
    required this.name,
    required this.daily,
    this.daysMask = 0,
  });

  final int? id;
  final String name;

  /// true = every day, false = only the days set in [daysMask].
  final bool daily;

  /// Bit 0 = Monday ... bit 6 = Sunday.
  final int daysMask;

  bool isDueOn(DateTime date) =>
      daily || (daysMask & (1 << (date.weekday - 1))) != 0;

  String get daysLabel {
    final parts = <String>[];
    for (var i = 0; i < 7; i++) {
      if ((daysMask & (1 << i)) != 0) parts.add(weekdayShort[i]);
    }
    return parts.join(', ');
  }

  Map<String, Object?> toInsertMap() => {
        'name': name,
        'is_daily': daily ? 1 : 0,
        'days_mask': daysMask,
        'archived': 0,
        'created_at': DateTime.now().toIso8601String(),
      };

  factory Habit.fromMap(Map<String, Object?> m) => Habit(
        id: m['id'] as int,
        name: m['name'] as String,
        daily: (m['is_daily'] as int) == 1,
        daysMask: m['days_mask'] as int,
      );
}
