import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/models.dart';
import '../data/services/database_service.dart';
import '../data/services/iap_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/spark_service.dart';
import '../data/services/habit_score_service.dart';
import '../core/constants/achievements.dart';
import '../core/constants/gamification.dart';
import '../core/constants/app_constants.dart';
import '../core/services/gamification_service.dart';

class AppController extends GetxController {
  static AppController get to => Get.find();

  final Rx<UserSettings> settings = UserSettings().obs;
  final RxList<Habit> habits = <Habit>[].obs;
  final RxList<HabitLog> todayLogs = <HabitLog>[].obs;
  final RxInt confettiTick = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isPremium = false.obs;

  /// Gamification service — XP, levels, badges.
  final GamificationService _gamification = GamificationService();

  /// For listening to XP/level changes in UI.
  GamificationProfile get gamificationProfile => _gamification.profile;

  /// Reactive caches — rebuilt whenever habits or todayLogs change.
  /// Used by UI to avoid calling the database inside Obx/Widget build methods.
  final RxMap<String, String> habitStatuses = <String, String>{}.obs;
  final RxMap<String, int> habitStreaks = <String, int>{}.obs;

  /// XP popup trigger — UI observes this to show XP gain animation.
  final RxInt xpPopupTick = 0.obs;
  final RxInt lastXpPopup = 0.obs;
  final RxInt lastLevel = 0.obs;

  void triggerConfetti() {
    confettiTick.value++;
  }

  @override
  void onInit() {
    super.onInit();
    _loadData();
    _rebuildCaches();
    _trackFirstUse();
    _incrementLaunchCount();
    // Load gamification data from database so XP/levels/badges persist across sessions
    _gamification.loadProfile();
    isLoading.value = false;
  }

  void _loadData() {
    settings.value = DatabaseService.getSettings();
    habits.value = DatabaseService.getActiveHabits();
    isPremium.value = settings.value.isPremium || IAPService.isPurchased;

    final today = DateTime.now();
    // Only include today's logs that belong to currently active habits.
    // This prevents stale logs from deleted habits from inflating the count.
    final allTodayLogs = DatabaseService.getLogsForDate(today);
    final activeIds = habits.map((h) => h.id).toSet();
    todayLogs.value = allTodayLogs.where((log) => activeIds.contains(log.habitId)).toList();

    NotificationService.syncAllHabitReminders(habits);
  }

  /// Rebuild reactive caches. Call after any data mutation.
  void _rebuildCaches() {
    final statuses = <String, String>{};
    final streaks = <String, int>{};
    final today = DateTime.now();
    for (final habit in habits) {
      final log = DatabaseService.getLogForHabitOnDate(habit.id, today);
      statuses[habit.id] = log?.status ?? HabitLog.statusPending;
      streaks[habit.id] = _computeStreak(habit.id);
    }
    habitStatuses.value = statuses;
    habitStreaks.value = streaks;
  }

  int _computeStreak(String habitId) {
    final logs = DatabaseService.getLogsForHabit(habitId);
    int streak = 0;
    DateTime checkDate = DateTime.now();
    for (final log in logs) {
      if (log.status == HabitLog.statusCompleted) {
        if (_isSameDay(log.date, checkDate) ||
            _isSameDay(log.date, checkDate.subtract(const Duration(days: 1)))) {
          streak++;
          checkDate = log.date;
        } else {
          break;
        }
      } else {
        break;
      }
    }
    return streak;
  }

  void _trackFirstUse() {
    if (settings.value.firstUseDate == null) {
      settings.value = settings.value.copyWith(firstUseDate: DateTime.now());
      DatabaseService.saveSettings(settings.value);
    }
  }

  void _incrementLaunchCount() {
    final newCount = settings.value.launchCount + 1;
    settings.value = settings.value.copyWith(launchCount: newCount);
    DatabaseService.saveSettings(settings.value);
  }

  bool get hasCompletedOnboarding => settings.value.hasCompletedOnboarding;

  bool get canAddMoreHabits {
    if (isPremium.value) return true;
    return habits.length < 3;
  }

  int get activeHabitsCount => habits.length;

  String getHabitStatus(String habitId) {
    return habitStatuses[habitId] ?? HabitLog.statusPending;
  }

  int getStreak(String habitId) {
    return habitStreaks[habitId] ?? 0;
  }

  int getBestStreak() {
    if (habits.isEmpty) return 0;
    int best = 0;
    for (final habit in habits) {
      final s = getStreak(habit.id);
      if (s > best) best = s;
    }
    return best;
  }

  Future<void> completeHabit(String habitId) async {
    final today = DateTime.now();
    final existingLog = DatabaseService.getLogForHabitOnDate(habitId, today);
    final HabitLog log;
    if (existingLog != null) {
      existingLog.status = HabitLog.statusCompleted;
      existingLog.completedAt = DateTime.now();
      await DatabaseService.saveLog(existingLog);
      log = existingLog;
    } else {
      log = HabitLog(
        id: '${habitId}_${today.millisecondsSinceEpoch}',
        habitId: habitId,
        date: today,
        status: HabitLog.statusCompleted,
        completedAt: DateTime.now(),
      );
      await DatabaseService.saveLog(log);
    }
    // Reload todayLogs, filtered to only active habits
    final activeIds = habits.map((h) => h.id).toSet();
    final allTodayLogs = DatabaseService.getLogsForDate(today);
    todayLogs.value = allTodayLogs.where((l) => activeIds.contains(l.habitId)).toList();
    _rebuildCaches();
    _checkAchievements();

    // Gamification: award XP and check badges
    final habit = habits.firstWhereOrNull((h) => h.id == habitId);
    if (habit != null) {
      final streak = getStreak(habitId);
      final xpGain = await _gamification.rewardHabitCompletion(
        habit: habit,
        log: log,
        currentStreak: streak,
      );
      _showXpGainPopup(xpGain);

      // Check perfect day bonus
      if (getTodayCompletedCount() == getTodayTotalCount() && getTodayTotalCount() > 0) {
        final perfectBonus = await _gamification.rewardPerfectDay(habitCount: getTodayTotalCount());
        if (perfectBonus != null && perfectBonus.totalXp > 0) {
          _showXpGainPopup(perfectBonus);
        }
      }

      // Award XP via HabitScoreService + SparkService integration
      await _awardXpForCompletion(habitId);
    }
  }

  Future<void> skipHabit(String habitId) async {
    final today = DateTime.now();
    final existingLog = DatabaseService.getLogForHabitOnDate(habitId, today);
    if (existingLog != null) {
      existingLog.status = HabitLog.statusSkipped;
      await DatabaseService.saveLog(existingLog);
    } else {
      final log = HabitLog(
        id: '${habitId}_${today.millisecondsSinceEpoch}',
        habitId: habitId,
        date: today,
        status: HabitLog.statusSkipped,
      );
      await DatabaseService.saveLog(log);
    }
    final activeIds = habits.map((h) => h.id).toSet();
    final allTodayLogs = DatabaseService.getLogsForDate(today);
    todayLogs.value = allTodayLogs.where((l) => activeIds.contains(l.habitId)).toList();
    _rebuildCaches();
    // Apply graceful score penalty for skipping
    await HabitScoreService.onHabitSkipped(habitId);
  }

  Future<void> undoHabitAction(String habitId) async {
    final today = DateTime.now();
    final existingLog = DatabaseService.getLogForHabitOnDate(habitId, today);
    if (existingLog != null) {
      await DatabaseService.deleteLog(existingLog.id);
    }
    final activeIds = habits.map((h) => h.id).toSet();
    final allTodayLogs = DatabaseService.getLogsForDate(today);
    todayLogs.value = allTodayLogs.where((l) => activeIds.contains(l.habitId)).toList();
    _rebuildCaches();
    // Revert score as if habit was skipped
    await HabitScoreService.onHabitSkipped(habitId);
  }

  Future<void> addHabit(Habit habit) async {
    await DatabaseService.saveHabit(habit);
    habits.value = DatabaseService.getActiveHabits();
    await NotificationService.scheduleHabitReminder(habit);
    _rebuildCaches();
    _checkAchievements();
  }

  Future<void> updateHabit(Habit habit) async {
    await DatabaseService.saveHabit(habit);
    habits.value = DatabaseService.getActiveHabits();
    await NotificationService.scheduleHabitReminder(habit);
    _rebuildCaches();
  }

  Future<void> archiveHabit(String habitId) async {
    final habit = DatabaseService.getHabit(habitId);
    if (habit != null) {
      habit.isArchived = true;
      await DatabaseService.saveHabit(habit);
      habits.value = DatabaseService.getActiveHabits();
      await NotificationService.cancelHabitReminder(habitId);
      // Remove archived habit's logs from today's count
      final today = DateTime.now();
      final activeIds = habits.map((h) => h.id).toSet();
      final allTodayLogs = DatabaseService.getLogsForDate(today);
      todayLogs.value = allTodayLogs.where((log) => activeIds.contains(log.habitId)).toList();
      _rebuildCaches();
    }
  }

  Future<void> deleteHabit(String habitId) async {
    await NotificationService.cancelHabitReminder(habitId);
    // MUST delete all logs for this habit — otherwise stale logs inflate today's count
    await DatabaseService.deleteLogsForHabit(habitId);
    await DatabaseService.deleteHabit(habitId);
    habits.value = DatabaseService.getActiveHabits();
    // Rebuild todayLogs to exclude logs from the deleted habit
    final today = DateTime.now();
    final activeIds = habits.map((h) => h.id).toSet();
    final allTodayLogs = DatabaseService.getLogsForDate(today);
    todayLogs.value = allTodayLogs.where((log) => activeIds.contains(log.habitId)).toList();
    _rebuildCaches();
  }

  Future<void> completeOnboarding() async {
    settings.value = settings.value.copyWith(hasCompletedOnboarding: true);
    await DatabaseService.saveSettings(settings.value);
  }

  Future<void> updateSettings(UserSettings newSettings) async {
    settings.value = newSettings;
    await DatabaseService.saveSettings(newSettings);
    isPremium.value = newSettings.isPremium || IAPService.isPurchased;
  }

  Future<void> setThemeMode(String mode) async {
    settings.value = settings.value.copyWith(themeMode: mode);
    await DatabaseService.saveSettings(settings.value);
    switch (mode) {
      case 'light':
        Get.changeThemeMode(ThemeMode.light);
        break;
      case 'dark':
        Get.changeThemeMode(ThemeMode.dark);
        break;
      default:
        Get.changeThemeMode(ThemeMode.system);
    }
  }

  ThemeMode get themeMode {
    switch (settings.value.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> activatePremium(String productId) async {
    settings.value = settings.value.copyWith(
      isPremium: true,
      premiumPurchaseId: productId,
    );
    await DatabaseService.saveSettings(settings.value);
    isPremium.value = true;
  }

  int getTodayCompletedCount() {
    // Only count logs from currently active habits scheduled for today.
    return todayLogs
        .where((log) =>
            log.status == HabitLog.statusCompleted &&
            habits.any((h) => h.id == log.habitId))
        .length;
  }

  int getTodayTotalCount() {
    // Only count habits that are scheduled for today (based on repeatDays).
    return habits.where((h) => h.isScheduledForToday()).length;
  }

  double getTodayCompletionRate() {
    final total = getTodayTotalCount();
    if (total == 0) return 0;
    return getTodayCompletedCount() / total;
  }

  int getTotalCompletedCount() {
    int total = 0;
    for (final habit in habits) {
      final logs = DatabaseService.getLogsForHabit(habit.id);
      total += logs.where((l) => l.status == HabitLog.statusCompleted).length;
    }
    return total;
  }

  void _checkAchievements() {
    final unlocked = List<String>.from(settings.value.unlockedAchievements);
    bool changed = false;

    for (final achievement in Achievement.all) {
      if (unlocked.contains(achievement.id)) continue;

      bool earned = false;
      switch (achievement.type) {
        case 'total':
          earned = getTotalCompletedCount() >= achievement.requiredValue;
          break;
        case 'streak':
          earned = getBestStreak() >= achievement.requiredValue;
          break;
        case 'perfect':
          if (habits.isNotEmpty && getTodayTotalCount() > 0) {
            earned = getTodayCompletedCount() >= getTodayTotalCount() &&
                getTodayTotalCount() >= achievement.requiredValue;
          }
          break;
        case 'days':
          earned = settings.value.launchCount >= achievement.requiredValue;
          break;
      }

      if (earned) {
        unlocked.add(achievement.id);
        changed = true;
        _showAchievementUnlock(achievement);
      }
    }

    if (changed) {
      settings.value = settings.value.copyWith(unlockedAchievements: unlocked);
      DatabaseService.saveSettings(settings.value);
    }
  }

  void _showAchievementUnlock(Achievement achievement) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: achievement.color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(achievement.icon, color: achievement.color, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('Achievement Unlocked!', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              achievement.title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: achievement.color),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(achievement.description, style: const TextStyle(fontSize: 14), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  void _showXpGainPopup(XpGain gain) {
    final hasLevelUp = gain.levelUp != null;
    final hasBadge = gain.newBadges.isNotEmpty;

    if (!hasLevelUp && !hasBadge && gain.totalXp <= 0) return;

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // XP gain header
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.vintageGold.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    gain.levelUp?.newIcon ?? '⭐',
                    style: const TextStyle(fontSize: 36),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.vintageGold,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '+${gain.totalXp}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (hasLevelUp) ...[
              Text(
                '🎉 Level Up!',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.vintageGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${gain.levelUp!.oldLevel} → ${gain.levelUp!.newLevel}',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.vintageGold,
                ),
              ),
              Text(
                gain.levelUp!.newTitle,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.vintageGold.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Text(
                '+${gain.totalXp} XP',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.vintageGold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Keep going!',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.vintageGold.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Bonuses list
            for (final bonus in gain.bonuses) ...[
              const SizedBox(height: 4),
              Text(
                bonus,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.vintageGold.withValues(alpha: 0.7),
                ),
              ),
            ],

            // Badges
            if (hasBadge) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'New Badge!',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              ...gain.newBadges.map((badge) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: badge.color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(badge.icon, style: const TextStyle(fontSize: 14)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(badge.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              )),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(hasLevelUp ? 'Awesome!' : 'Nice!'),
          ),
        ],
      ),
    );
  }

  Future<void> useStreakFreeze() async {
    final success = await _gamification.useStreakFreeze();
    if (success) {
      settings.value = settings.value.copyWith(
        streakFreezeCount: settings.value.streakFreezeCount - 1,
      );
      Get.snackbar(
        '🧊 Streak Freeze Used',
        'Your streak is safe!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'No Streak Freezes',
        'Complete more habits to earn Streak Freezes!',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Award XP for completing a habit. Called from completeHabit().
  /// Integrates with HabitScoreService (forgiving algorithm) and SparkService (virtual pet).
  Future<void> _awardXpForCompletion(String habitId) async {
    try {
      final xp = await HabitScoreService.onHabitCompleted(habitId);
      if (xp > 0) {
        final spark = await SparkService.feedSpark(
          xpEarned: xp,
          mood: 'happy',
        );
        triggerXpPopup(xp, spark.level);
      }
    } catch (_) {}
  }

  /// Trigger XP popup animation in UI.
  void triggerXpPopup(int xp, int newLevel) {
    xpPopupTick.value++;
    lastXpPopup.value = xp;
    lastLevel.value = newLevel;
  }

  List<Achievement> get unlockedAchievements {
    return Achievement.all
        .where((a) => settings.value.unlockedAchievements.contains(a.id))
        .toList();
  }

  List<Achievement> get lockedAchievements {
    return Achievement.all
        .where((a) => !settings.value.unlockedAchievements.contains(a.id))
        .toList();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void refresh() {
    _loadData();
    _rebuildCaches();
  }
}
