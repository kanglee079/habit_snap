import '../../data/models/models.dart';

/// Sort habits by [Habit.reminderTime] (HH:mm). Habits without time go last.
List<Habit> sortHabitsByReminderTime(Iterable<Habit> habits) {
  int minutesOfDay(Habit h) {
    final raw = h.reminderTime?.trim();
    if (raw == null || raw.isEmpty) return 24 * 60 + 999;
    final parts = raw.split(':');
    final hh = int.tryParse(parts[0]) ?? 24;
    final mm = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return hh.clamp(0, 23) * 60 + mm.clamp(0, 59);
  }

  final copy = List<Habit>.from(habits);
  copy.sort((a, b) {
    final c = minutesOfDay(a).compareTo(minutesOfDay(b));
    if (c != 0) return c;
    return a.title.compareTo(b.title);
  });
  return copy;
}
