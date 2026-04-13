import 'package:flutter/foundation.dart';
import '../constants/gamification.dart';
import '../../data/models/models.dart';
import '../../data/services/database_service.dart';

/// Service quản lý gamification: XP, levels, badges, challenges.
///
/// Được khởi tạo khi app load và cập nhật mỗi khi user hoàn thành habit.
class GamificationService {
  static final GamificationService _instance = GamificationService._internal();
  factory GamificationService() => _instance;
  GamificationService._internal() {
    _profileController = ValueNotifier<GamificationProfile>(_profile);
  }

  GamificationProfile _profile = const GamificationProfile();
  GamificationProfile get profile => _profile;

  late final ValueNotifier<GamificationProfile> _profileController;
  ValueListenable<GamificationProfile> get profileListenable => _profileController;

  List<Badge> get earnedBadges {
    return Badge.all
        .where((b) => _profile.earnedBadges.contains(b.id))
        .toList();
  }

  List<Badge> get lockedBadges {
    return Badge.all
        .where((b) => !_profile.earnedBadges.contains(b.id))
        .toList();
  }

  // ---- Load profile from database ----

  Future<void> loadProfile() async {
    final settings = DatabaseService.getSettings();
    _profile = GamificationProfile(
      totalXp: settings.totalXp,
      level: XpConfig.levelFromXp(settings.totalXp),
      earnedBadges: settings.earnedBadges,
      streakFreezeAvailable: settings.streakFreezeCount,
      longestStreak: settings.longestStreak,
      lastActiveDate: settings.lastActiveDate,
    );
    _profileController.value = _profile;
  }

  Future<void> _saveProfile() async {
    final settings = DatabaseService.getSettings();
    final updated = settings.copyWith(
      totalXp: _profile.totalXp,
      earnedBadges: _profile.earnedBadges,
      streakFreezeCount: _profile.streakFreezeAvailable,
      longestStreak: _profile.longestStreak,
      lastActiveDate: _profile.lastActiveDate,
    );
    await DatabaseService.saveSettings(updated);
  }

  // ---- XP & Level Management ----

  /// Thêm XP và kiểm tra level up.
  /// Trả về thông tin về level up nếu có.
  LevelUpInfo? addXp(int amount, {String? reason}) {
    final oldLevel = _profile.level;
    final oldXp = _profile.totalXp;
    final newTotalXp = oldXp + amount;
    final newLevel = XpConfig.levelFromXp(newTotalXp);

    _profile = _profile.copyWith(
      totalXp: newTotalXp,
      level: newLevel,
    );
    _profileController.value = _profile;
    _saveProfile();

    if (newLevel > oldLevel) {
      return LevelUpInfo(
        oldLevel: oldLevel,
        newLevel: newLevel,
        xpEarned: amount,
        newTitle: XpConfig.levelTitle(newLevel),
        newIcon: XpConfig.levelIcon(newLevel),
      );
    }
    return null;
  }

  /// Thưởng XP khi hoàn thành habit.
  Future<XpGain> rewardHabitCompletion({
    required Habit habit,
    required HabitLog log,
    required int currentStreak,
  }) async {
    int xp = XpConfig.xpPerHabit;
    final bonuses = <String>[];
    final newBadges = <Badge>[];

    // Check for early bird / night owl badges
    if (log.completedAt != null) {
      final hour = log.completedAt!.hour;
      if (hour < 7) {
        newBadges.addAll(_tryEarnBadge('early_bird'));
      }
      if (hour >= 22) {
        newBadges.addAll(_tryEarnBadge('night_owl'));
      }
    }

    // Check total completions badges
    final total = _getTotalCompletions() + 1; // +1 for this one
    if (total == 1) newBadges.addAll(_tryEarnBadge('first_done'));
    if (total >= 50) newBadges.addAll(_tryEarnBadge('total_50'));
    if (total >= 100) newBadges.addAll(_tryEarnBadge('total_100'));
    if (total >= 500) newBadges.addAll(_tryEarnBadge('total_500'));
    if (total >= 1000) newBadges.addAll(_tryEarnBadge('total_1000'));

    // Streak badges
    if (currentStreak >= 3) newBadges.addAll(_tryEarnBadge('streak_3'));
    if (currentStreak >= 7) newBadges.addAll(_tryEarnBadge('streak_7'));
    if (currentStreak >= 14) newBadges.addAll(_tryEarnBadge('streak_14'));
    if (currentStreak >= 30) newBadges.addAll(_tryEarnBadge('streak_30'));
    if (currentStreak >= 100) newBadges.addAll(_tryEarnBadge('streak_100'));

    // Streak XP bonus
    final streakXp = currentStreak * XpConfig.xpStreakDaily;
    xp += streakXp;
    if (currentStreak > 0) {
      bonuses.add('+$streakXp streak bonus (x$currentStreak)');
    }

    // Add XP
    final levelUp = addXp(xp, reason: 'Completed: ${habit.title}');

    return XpGain(
      baseXp: XpConfig.xpPerHabit,
      bonuses: bonuses,
      totalXp: xp,
      levelUp: levelUp,
      newBadges: newBadges,
    );
  }

  /// Thưởng XP cho perfect day (hoàn thành tất cả habits trong ngày).
  Future<XpGain?> rewardPerfectDay({required int habitCount}) async {
    final xp = XpConfig.xpPerfectDayBonus;
    final bonuses = <String>['+${XpConfig.xpPerfectDayBonus} perfect day bonus!'];
    final newBadges = <Badge>[];

    newBadges.addAll(_tryEarnBadge('perfect_1'));

    // Check perfect week (tracked separately)
    final settings = DatabaseService.getSettings();
    final perfectDaysThisWeek = settings.perfectDaysThisWeek + 1;
    final updatedSettings = settings.copyWith(perfectDaysThisWeek: perfectDaysThisWeek);
    await DatabaseService.saveSettings(updatedSettings);

    if (perfectDaysThisWeek >= 7) {
      newBadges.addAll(_tryEarnBadge('perfect_7'));
    }
    if (perfectDaysThisWeek >= 30) {
      newBadges.addAll(_tryEarnBadge('perfect_30'));
    }

    final levelUp = addXp(xp, reason: 'Perfect day bonus');

    return XpGain(
      baseXp: 0,
      bonuses: bonuses,
      totalXp: xp,
      levelUp: levelUp,
      newBadges: newBadges,
    );
  }

  // ---- Badge Management ----

  List<Badge> _tryEarnBadge(String badgeId) {
    if (_profile.earnedBadges.contains(badgeId)) return [];
    final badge = Badge.getById(badgeId);
    if (badge == null) return [];

    _profile = _profile.copyWith(
      earnedBadges: [..._profile.earnedBadges, badgeId],
    );
    _profileController.value = _profile;
    _saveProfile();
    debugPrint('[Gamification] Badge earned: ${badge.name}');
    return [badge];
  }

  // ---- Streak Freeze ----

  Future<bool> useStreakFreeze() async {
    if (_profile.streakFreezeAvailable <= 0) return false;

    _profile = _profile.copyWith(
      streakFreezeAvailable: _profile.streakFreezeAvailable - 1,
      lastStreakFreezeUsed: DateTime.now(),
    );
    _profileController.value = _profile;
    _saveProfile();
    _tryEarnBadge('streak_freeze_used');
    return true;
  }

  void refillStreakFreeze() {
    _profile = _profile.copyWith(
      streakFreezeAvailable: _profile.streakFreezeAvailable + 1,
    );
    _profileController.value = _profile;
    _saveProfile();
  }

  // ---- Active Date Tracking ----

  void updateLastActiveDate() {
    _profile = _profile.copyWith(lastActiveDate: DateTime.now());
    _profileController.value = _profile;
  }

  void updateLongestStreak(int streak) {
    if (streak > _profile.longestStreak) {
      _profile = _profile.copyWith(longestStreak: streak);
      _profileController.value = _profile;
      _saveProfile();
    }
  }

  // ---- Helpers ----

  int _getTotalCompletions() {
    final settings = DatabaseService.getSettings();
    return settings.totalXp ~/ XpConfig.xpPerHabit;
  }

  void dispose() {
    _profileController.dispose();
  }
}

/// Thông tin khi user lên level.
class LevelUpInfo {
  final int oldLevel;
  final int newLevel;
  final int xpEarned;
  final String newTitle;
  final String newIcon;

  const LevelUpInfo({
    required this.oldLevel,
    required this.newLevel,
    required this.xpEarned,
    required this.newTitle,
    required this.newIcon,
  });
}

/// Thông tin XP khi hoàn thành habit.
class XpGain {
  final int baseXp;
  final List<String> bonuses;
  final int totalXp;
  final LevelUpInfo? levelUp;
  final List<Badge> newBadges;

  const XpGain({
    required this.baseXp,
    required this.bonuses,
    required this.totalXp,
    this.levelUp,
    this.newBadges = const [],
  });
}
