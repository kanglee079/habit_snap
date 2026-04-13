import 'package:flutter/material.dart';

/// XP (Experience Points) configuration for the gamification system.
class XpConfig {
  /// XP earned per completed habit.
  static const int xpPerHabit = 10;

  /// Bonus XP for completing ALL habits in a day (perfect day).
  static const int xpPerfectDayBonus = 25;

  /// XP earned per day of streak (multiplied by streak length).
  /// e.g. day 7 of streak = 7 * xpStreakDaily = 70 XP
  static const int xpStreakDaily = 10;

  /// XP bonus for completing a weekly challenge.
  static const int xpWeeklyChallenge = 100;

  /// XP bonus for completing a monthly challenge.
  static const int xpMonthlyChallenge = 300;

  /// XP required for each level. Starts at level 1.
  /// Formula: level * 100 XP base
  static int xpForLevel(int level) => level * 100;

  /// Total XP needed to reach a specific level from level 0.
  static int totalXpForLevel(int level) {
    int total = 0;
    for (int i = 1; i <= level; i++) {
      total += xpForLevel(i);
    }
    return total;
  }

  /// Calculate level from total XP earned.
  static int levelFromXp(int totalXp) {
    int level = 1;
    int accumulated = 0;
    while (accumulated + xpForLevel(level) <= totalXp) {
      accumulated += xpForLevel(level);
      level++;
    }
    return level;
  }

  /// Calculate progress to next level (0.0 to 1.0).
  static double progressToNextLevel(int totalXp) {
    final level = levelFromXp(totalXp);
    final currentLevelXp = totalXpForLevel(level - 1);
    final nextLevelXp = xpForLevel(level);
    final xpInCurrentLevel = totalXp - currentLevelXp;
    return (xpInCurrentLevel / nextLevelXp).clamp(0.0, 1.0);
  }

  /// Level titles based on level number.
  static String levelTitle(int level) {
    if (level < 5) return 'Beginner';
    if (level < 10) return 'Apprentice';
    if (level < 15) return 'Practitioner';
    if (level < 20) return 'Expert';
    if (level < 30) return 'Master';
    if (level < 50) return 'Legend';
    return 'Mythic';
  }

  /// Emoji icon for each level tier.
  static String levelIcon(int level) {
    if (level < 5) return '🌱';
    if (level < 10) return '⚡';
    if (level < 15) return '🔥';
    if (level < 20) return '💎';
    if (level < 30) return '👑';
    if (level < 50) return '🏆';
    return '⭐';
  }
}

/// User's gamification profile — XP, level, badges, etc.
class GamificationProfile {
  final int totalXp;
  final int level;
  final List<String> earnedBadges;
  final int streakFreezeAvailable;
  final DateTime? lastStreakFreezeUsed;
  final int longestStreak;
  final DateTime? lastActiveDate;

  const GamificationProfile({
    this.totalXp = 0,
    this.level = 1,
    this.earnedBadges = const [],
    this.streakFreezeAvailable = 3,
    this.lastStreakFreezeUsed,
    this.longestStreak = 0,
    this.lastActiveDate,
  });

  double get progressToNextLevel => XpConfig.progressToNextLevel(totalXp);
  String get levelTitle => XpConfig.levelTitle(level);
  String get levelIcon => XpConfig.levelIcon(level);

  GamificationProfile copyWith({
    int? totalXp,
    int? level,
    List<String>? earnedBadges,
    int? streakFreezeAvailable,
    DateTime? lastStreakFreezeUsed,
    int? longestStreak,
    DateTime? lastActiveDate,
  }) {
    return GamificationProfile(
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      earnedBadges: earnedBadges ?? this.earnedBadges,
      streakFreezeAvailable: streakFreezeAvailable ?? this.streakFreezeAvailable,
      lastStreakFreezeUsed: lastStreakFreezeUsed ?? this.lastStreakFreezeUsed,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }
}

/// A badge that users can earn through various achievements.
class Badge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final Color color;
  final BadgeRarity rarity;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.rarity,
  });

  static const List<Badge> all = [
    // Streak badges
    Badge(id: 'streak_3', name: 'On Fire', description: '3-day streak', icon: '🔥', color: Color(0xFFFF6B35), rarity: BadgeRarity.bronze),
    Badge(id: 'streak_7', name: 'Week Warrior', description: '7-day streak', icon: '💪', color: Color(0xFFFFB800), rarity: BadgeRarity.silver),
    Badge(id: 'streak_14', name: 'Fortnight', description: '14-day streak', icon: '⚡', color: Color(0xFFFFB800), rarity: BadgeRarity.silver),
    Badge(id: 'streak_30', name: 'Monthly Master', description: '30-day streak', icon: '👑', color: Color(0xFF9B59B6), rarity: BadgeRarity.gold),
    Badge(id: 'streak_100', name: 'Century', description: '100-day streak', icon: '🏆', color: Color(0xFFFFD700), rarity: BadgeRarity.legendary),

    // Completion badges
    Badge(id: 'first_done', name: 'First Step', description: 'Complete first habit', icon: '🌱', color: Color(0xFF27AE60), rarity: BadgeRarity.bronze),
    Badge(id: 'total_50', name: 'Habit Builder', description: '50 total completions', icon: '🏗️', color: Color(0xFF3498DB), rarity: BadgeRarity.silver),
    Badge(id: 'total_100', name: 'Century Club', description: '100 total completions', icon: '💯', color: Color(0xFFFFB800), rarity: BadgeRarity.gold),
    Badge(id: 'total_500', name: 'Habit Hero', description: '500 total completions', icon: '🦸', color: Color(0xFF9B59B6), rarity: BadgeRarity.gold),
    Badge(id: 'total_1000', name: 'Legend', description: '1000 total completions', icon: '🌟', color: Color(0xFFFFD700), rarity: BadgeRarity.legendary),

    // Perfect day badges
    Badge(id: 'perfect_1', name: 'Perfect Day', description: 'Complete all habits in a day', icon: '✨', color: Color(0xFFE74C3C), rarity: BadgeRarity.bronze),
    Badge(id: 'perfect_7', name: 'Flawless Week', description: '7 perfect days', icon: '💎', color: Color(0xFF3498DB), rarity: BadgeRarity.silver),
    Badge(id: 'perfect_30', name: 'Flawless Month', description: '30 perfect days', icon: '💫', color: Color(0xFF9B59B6), rarity: BadgeRarity.gold),

    // Challenge badges
    Badge(id: 'challenge_1', name: 'Challenger', description: 'Complete first challenge', icon: '🎯', color: Color(0xFF27AE60), rarity: BadgeRarity.bronze),
    Badge(id: 'challenge_10', name: 'Challenge Seeker', description: 'Complete 10 challenges', icon: '🎮', color: Color(0xFF3498DB), rarity: BadgeRarity.silver),
    Badge(id: 'challenge_50', name: 'Challenge Champion', description: 'Complete 50 challenges', icon: '🏅', color: Color(0xFFFFB800), rarity: BadgeRarity.gold),

    // Special badges
    Badge(id: 'early_bird', name: 'Early Bird', description: 'Complete a habit before 7 AM', icon: '🐦', color: Color(0xFFFFB800), rarity: BadgeRarity.silver),
    Badge(id: 'night_owl', name: 'Night Owl', description: 'Complete a habit after 10 PM', icon: '🦉', color: Color(0xFF9B59B6), rarity: BadgeRarity.silver),
    Badge(id: 'social_share', name: 'Social Star', description: 'Share your achievement', icon: '📤', color: Color(0xFF3498DB), rarity: BadgeRarity.bronze),
    Badge(id: 'streak_freeze_used', name: 'Smart Saver', description: 'Use your first Streak Freeze', icon: '🧊', color: Color(0xFF06B6D4), rarity: BadgeRarity.silver),
  ];

  static Badge? getById(String id) {
    try {
      return all.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }
}

enum BadgeRarity {
  bronze,
  silver,
  gold,
  legendary;

  Color get color {
    switch (this) {
      case BadgeRarity.bronze:
        return const Color(0xFFCD7F32);
      case BadgeRarity.silver:
        return const Color(0xFFC0C0C0);
      case BadgeRarity.gold:
        return const Color(0xFFFFD700);
      case BadgeRarity.legendary:
        return const Color(0xFFFF4500);
    }
  }

  String get label {
    switch (this) {
      case BadgeRarity.bronze:
        return 'Bronze';
      case BadgeRarity.silver:
        return 'Silver';
      case BadgeRarity.gold:
        return 'Gold';
      case BadgeRarity.legendary:
        return 'Legendary';
    }
  }
}

/// A weekly challenge that rotates.
class WeeklyChallenge {
  final String id;
  final String title;
  final String description;
  final String icon;
  final Color color;
  final int targetValue;
  final String targetUnit;
  final int xpReward;
  final DateTime startDate;
  final DateTime endDate;

  const WeeklyChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.targetValue,
    required this.targetUnit,
    required this.xpReward,
    required this.startDate,
    required this.endDate,
  });

  static List<WeeklyChallenge> generateForWeek(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    return [
      WeeklyChallenge(
        id: 'perfect_week_${weekStart.millisecondsSinceEpoch}',
        title: 'Perfect Week',
        description: 'Complete all habits every day this week',
        icon: '🎯',
        color: const Color(0xFF3498DB),
        targetValue: 7,
        targetUnit: 'perfect days',
        xpReward: 150,
        startDate: weekStart,
        endDate: weekEnd,
      ),
      WeeklyChallenge(
        id: 'streak_boost_${weekStart.millisecondsSinceEpoch}',
        title: 'Streak Booster',
        description: 'Grow your streak by 7 or more days',
        icon: '🔥',
        color: const Color(0xFFFF6B35),
        targetValue: 7,
        targetUnit: 'day streak',
        xpReward: 100,
        startDate: weekStart,
        endDate: weekEnd,
      ),
      WeeklyChallenge(
        id: 'volume_${weekStart.millisecondsSinceEpoch}',
        title: 'Volume King',
        description: 'Complete 21 or more habits this week',
        icon: '📊',
        color: const Color(0xFF27AE60),
        targetValue: 21,
        targetUnit: 'habits',
        xpReward: 80,
        startDate: weekStart,
        endDate: weekEnd,
      ),
      WeeklyChallenge(
        id: 'early_bird_${weekStart.millisecondsSinceEpoch}',
        title: 'Early Riser',
        description: 'Complete a habit before 8 AM for 5 days',
        icon: '🐦',
        color: const Color(0xFFFFB800),
        targetValue: 5,
        targetUnit: 'early completions',
        xpReward: 60,
        startDate: weekStart,
        endDate: weekEnd,
      ),
    ];
  }
}
