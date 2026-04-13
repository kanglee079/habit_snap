import 'package:hive/hive.dart';

part 'habit_score.g.dart';

@HiveType(typeId: 5)
class HabitScore extends HiveObject {
  @HiveField(0)
  final String habitId;

  @HiveField(1)
  double score;

  @HiveField(2)
  int streak;

  @HiveField(3)
  int bestStreak;

  @HiveField(4)
  DateTime lastCompletedAt;

  @HiveField(5)
  int gracePeriodsUsed;

  @HiveField(6)
  int gracePeriodsRemaining;

  @HiveField(7)
  DateTime weekStart;

  HabitScore({
    required this.habitId,
    this.score = 100.0,
    this.streak = 0,
    this.bestStreak = 0,
    DateTime? lastCompletedAt,
    this.gracePeriodsUsed = 0,
    this.gracePeriodsRemaining = 1,
    DateTime? weekStart,
  }) : lastCompletedAt = lastCompletedAt ?? DateTime.now(),
       weekStart = weekStart ?? _startOfWeek(DateTime.now());

  static DateTime _startOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }

  void checkWeekReset() {
    final now = DateTime.now();
    if (now.isAfter(weekStart.add(const Duration(days: 7)))) {
      gracePeriodsRemaining = 1;
      gracePeriodsUsed = 0;
      weekStart = _startOfWeek(now);
    }
  }
}
