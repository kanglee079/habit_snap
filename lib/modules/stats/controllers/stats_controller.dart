import 'package:get/get.dart';
import '../../../controllers/app_controller.dart';
import '../../../data/models/models.dart';
import '../../../data/services/database_service.dart';

/// StatsController
///
/// State management:
/// - Habits/logs thay đổi ở AppController → tự động recalculate
/// - Khi user chuyển tab về Stats → recalculate ngay
/// - Dùng debounce 500ms để tránh recalculate spam khi user thao tác nhanh
class StatsController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool hasData = false.obs;
  final RxInt currentStreak = 0.obs;
  final RxInt bestStreak = 0.obs;
  final RxDouble weeklyRate = 0.0.obs;
  final RxList<double> weeklyData = <double>[].obs;
  final RxList<Map<String, dynamic>> habitStats = <Map<String, dynamic>>[].obs;

  AppController get appController => AppController.to;

  // ---- Reactive subscriptions (Workers) ---------------------------------

  @override
  void onInit() {
    super.onInit();

    // Khi habits thay đổi → full recalculate
    ever(appController.habits, (_) => loadStats());

    // Khi todayLogs thay đổi → debounced recalculate
    // Debounce 500ms: nếu logs thay đổi liên tục (complete nhiều habit liên tiếp),
    // chỉ recalculate 1 lần sau 500ms
    debounce(
      appController.todayLogs,
      (_) => loadStats(),
      time: const Duration(milliseconds: 500),
    );

    loadStats();
  }

  // ---- Public API -------------------------------------------------------

  /// Force reload — gọi khi pull-to-refresh
  Future<void> loadStats() async {
    if (isLoading.value) return;

    isLoading.value = true;

    await _calculateCurrentStreak();
    await _calculateBestStreak();
    await _calculateWeeklyRate();
    await _calculateWeeklyData();
    await _calculateHabitStats();

    hasData.value = appController.habits.isNotEmpty;
    isLoading.value = false;
  }

  // ---- Calculations ----------------------------------------------------

  Future<void> _calculateCurrentStreak() async {
    int maxStreak = 0;
    final habits = appController.habits;

    for (final habit in habits) {
      int streak = 0;
      DateTime checkDate = DateTime.now();

      while (true) {
        final log = DatabaseService.getLogForHabitOnDate(habit.id, checkDate);
        if (log?.status == HabitLog.statusCompleted) {
          streak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      }

      if (streak > maxStreak) {
        maxStreak = streak;
      }
    }

    currentStreak.value = maxStreak;
  }

  Future<void> _calculateBestStreak() async {
    int maxBestStreak = 0;
    final habits = appController.habits;

    for (final habit in habits) {
      final logs = DatabaseService.getLogsForHabit(habit.id);
      logs.sort((a, b) => b.date.compareTo(a.date));

      int streak = 0;
      int best = 0;
      DateTime? lastDate;

      for (final log in logs) {
        if (log.status == HabitLog.statusCompleted) {
          if (lastDate == null ||
              log.date.difference(lastDate).inDays == 1 ||
              _isSameDay(log.date, lastDate)) {
            streak++;
          } else {
            streak = 1;
          }
          lastDate = log.date;
          if (streak > best) best = streak;
        } else {
          streak = 0;
          lastDate = null;
        }
      }

      if (best > maxBestStreak) {
        maxBestStreak = best;
      }
    }

    bestStreak.value = maxBestStreak;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _calculateWeeklyRate() async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    int completed = 0;
    int total = 0;

    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final logs = DatabaseService.getLogsForDate(day);

      for (final habit in appController.habits) {
        total++;
        final log = logs.where((l) => l.habitId == habit.id).firstOrNull;
        if (log?.status == HabitLog.statusCompleted) {
          completed++;
        }
      }
    }

    weeklyRate.value = total > 0 ? completed / total : 0;
  }

  Future<void> _calculateWeeklyData() async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final data = <double>[];

    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final logs = DatabaseService.getLogsForDate(day);
      final habits = appController.habits;

      if (habits.isEmpty) {
        data.add(0);
        continue;
      }

      int completed = 0;
      for (final habit in habits) {
        final log = logs.where((l) => l.habitId == habit.id).firstOrNull;
        if (log?.status == HabitLog.statusCompleted) {
          completed++;
        }
      }

      data.add(completed / habits.length);
    }

    weeklyData.value = data;
  }

  Future<void> _calculateHabitStats() async {
    final stats = <Map<String, dynamic>>[];

    for (final habit in appController.habits) {
      final logs = DatabaseService.getLogsForHabit(habit.id);
      final completedLogs = logs.where((l) => l.status == HabitLog.statusCompleted).length;
      final totalLogs = logs.length;
      final rate = totalLogs > 0 ? completedLogs / totalLogs : 0.0;

      int streak = 0;
      DateTime checkDate = DateTime.now();
      while (true) {
        final log = DatabaseService.getLogForHabitOnDate(habit.id, checkDate);
        if (log?.status == HabitLog.statusCompleted) {
          streak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      }

      stats.add({
        'habit': habit,
        'completed': completedLogs,
        'total': totalLogs,
        'rate': rate,
        'streak': streak,
      });
    }

    stats.sort((a, b) => (b['rate'] as double).compareTo(a['rate'] as double));
    habitStats.value = stats;
  }

  String get mostConsistentHabit {
    if (habitStats.isEmpty) return '-';
    return habitStats.first['habit'].title as String;
  }
}
