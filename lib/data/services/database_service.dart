import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';
import 'moment_service.dart';
import 'spark_service.dart';
import 'habit_score_service.dart';

/// Proxy để expose SparkService instance qua DatabaseService.
/// Chuyển tiếp các lời gọi đến SparkService.
class SparkServiceProxy {
  Spark getOrCreateSpark() => SparkService.getOrCreateSpark();
  Future<void> renameSpark(String nickname) => SparkService.renameSpark(nickname);
  Future<Spark> feedSpark({required int xpEarned, required String mood}) =>
      SparkService.feedSpark(xpEarned: xpEarned, mood: mood);
  Future<void> decayMood() => SparkService.decayMood();
  Future<void> resetSpark() => SparkService.resetSpark();
}

class DatabaseService {
  static const String habitsBox = 'habits';
  static const String logsBox = 'habit_logs';
  static const String settingsBox = 'settings';

  /// Proxy đến SparkService.
  static final SparkServiceProxy sparkService = SparkServiceProxy();

  static Future<void> init() async {
    await Hive.initFlutter();
    
    Hive.registerAdapter(HabitAdapter());
    Hive.registerAdapter(HabitLogAdapter());
    Hive.registerAdapter(UserSettingsAdapter());
    
    await Hive.openBox<Habit>(habitsBox);
    await Hive.openBox<HabitLog>(logsBox);
    await Hive.openBox<UserSettings>(settingsBox);
    
    // 初始化新服务
    await MomentService.init();
    await SparkService.init();
    await HabitScoreService.init();
  }

  static Box<Habit> get habitsBoxInstance => Hive.box<Habit>(habitsBox);
  static Box<HabitLog> get logsBoxInstance => Hive.box<HabitLog>(logsBox);
  static Box<UserSettings> get settingsBoxInstance => Hive.box<UserSettings>(settingsBox);

  // Habits
  static List<Habit> getAllHabits() {
    return habitsBoxInstance.values.where((h) => !h.isArchived).toList();
  }

  static List<Habit> getActiveHabits() {
    return habitsBoxInstance.values
        .where((h) => !h.isArchived && h.repeatDays.isNotEmpty)
        .toList();
  }

  static Future<void> saveHabit(Habit habit) async {
    await habitsBoxInstance.put(habit.id, habit);
  }

  static Future<void> deleteHabit(String id) async {
    await habitsBoxInstance.delete(id);
  }

  static Habit? getHabit(String id) {
    return habitsBoxInstance.get(id);
  }

  // Habit Logs
  static List<HabitLog> getLogsForDate(DateTime date) {
    final dateStr = _dateToString(date);
    return logsBoxInstance.values.where((log) {
      return _dateToString(log.date) == dateStr;
    }).toList();
  }

  static List<HabitLog> getLogsForHabit(String habitId) {
    return logsBoxInstance.values
        .where((log) => log.habitId == habitId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static HabitLog? getLogForHabitOnDate(String habitId, DateTime date) {
    final dateStr = _dateToString(date);
    try {
      return logsBoxInstance.values.firstWhere(
        (log) => log.habitId == habitId && _dateToString(log.date) == dateStr,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveLog(HabitLog log) async {
    await logsBoxInstance.put(log.id, log);
  }

  static Future<void> deleteLog(String id) async {
    await logsBoxInstance.delete(id);
  }

  static Future<void> deleteLogsForHabit(String habitId) async {
    final keysToDelete = logsBoxInstance.values
        .where((log) => log.habitId == habitId)
        .map((log) => log.id)
        .toList();
    for (final key in keysToDelete) {
      await logsBoxInstance.delete(key);
    }
  }

  static List<HabitLog> getLogsInRange(DateTime start, DateTime end) {
    return logsBoxInstance.values.where((log) {
      return log.date.isAfter(start.subtract(const Duration(days: 1))) &&
          log.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  // Settings
  static UserSettings getSettings() {
    return settingsBoxInstance.get('user') ?? UserSettings();
  }

  static Future<void> saveSettings(UserSettings settings) async {
    await settingsBoxInstance.put('user', settings);
  }

  // Utils
  static String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static Future<void> clearAllData() async {
    await habitsBoxInstance.clear();
    await logsBoxInstance.clear();
    await settingsBoxInstance.clear();
  }
}
