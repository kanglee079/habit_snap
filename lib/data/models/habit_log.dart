import 'package:hive/hive.dart';

part 'habit_log.g.dart';

@HiveType(typeId: 1)
class HabitLog extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String habitId;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String status;

  @HiveField(4)
  DateTime? completedAt;

  HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.status,
    this.completedAt,
  });

  static const String statusPending = 'pending';
  static const String statusCompleted = 'completed';
  static const String statusSkipped = 'skipped';

  HabitLog copyWith({
    String? id,
    String? habitId,
    DateTime? date,
    String? status,
    DateTime? completedAt,
  }) {
    return HabitLog(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
