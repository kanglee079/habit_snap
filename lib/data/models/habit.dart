import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String icon;

  @HiveField(3)
  int colorValue;

  @HiveField(4)
  String? reminderTime;

  @HiveField(5)
  List<int> repeatDays;

  @HiveField(6)
  String? note;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  bool isArchived;

  @HiveField(9)
  bool isPremium;

  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.colorValue,
    this.reminderTime,
    this.repeatDays = const [1, 2, 3, 4, 5, 6, 7],
    this.note,
    required this.createdAt,
    this.isArchived = false,
    this.isPremium = false,
  });

  Habit copyWith({
    String? id,
    String? title,
    String? icon,
    int? colorValue,
    String? reminderTime,
    List<int>? repeatDays,
    String? note,
    DateTime? createdAt,
    bool? isArchived,
    bool? isPremium,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
      reminderTime: reminderTime ?? this.reminderTime,
      repeatDays: repeatDays ?? this.repeatDays,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  /// Check if this habit is scheduled for today.
  /// Uses the habit's repeatDays list (1=Mon, 7=Sun) against today's weekday.
  bool isScheduledForToday() {
    if (repeatDays.isEmpty) return false;
    if (repeatDays.length == 7) return true; // everyday shortcut
    final todayWeekday = DateTime.now().weekday; // 1=Mon, 7=Sun
    return repeatDays.contains(todayWeekday);
  }
}
