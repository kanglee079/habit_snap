import 'package:hive/hive.dart';

part 'user_settings.g.dart';

@HiveType(typeId: 2)
class UserSettings extends HiveObject {
  @HiveField(0)
  bool hasCompletedOnboarding;

  @HiveField(1)
  String themeMode;

  @HiveField(2)
  String dailyReminderTime;

  @HiveField(3)
  bool reReminderEnabled;

  @HiveField(4)
  int reReminderMinutes;

  @HiveField(5)
  List<String> selectedGoals;

  @HiveField(6)
  bool isPremium;

  @HiveField(7)
  DateTime? premiumExpiresAt;

  @HiveField(8)
  String? premiumPurchaseId;

  @HiveField(9)
  int streakFreezeCount;

  @HiveField(10)
  DateTime? lastStreakFreezeUsed;

  @HiveField(11)
  List<String> unlockedAchievements;

  @HiveField(12)
  DateTime? firstUseDate;

  @HiveField(13)
  int launchCount;

  @HiveField(14)
  int totalXp;

  @HiveField(15)
  List<String> earnedBadges;

  @HiveField(16)
  int longestStreak;

  @HiveField(17)
  DateTime? lastActiveDate;

  @HiveField(18)
  int perfectDaysThisWeek;

  UserSettings({
    this.hasCompletedOnboarding = false,
    this.themeMode = 'system',
    this.dailyReminderTime = '09:00',
    this.reReminderEnabled = false,
    this.reReminderMinutes = 60,
    this.selectedGoals = const [],
    this.isPremium = false,
    this.premiumExpiresAt,
    this.premiumPurchaseId,
    this.streakFreezeCount = 3,
    this.lastStreakFreezeUsed,
    this.unlockedAchievements = const [],
    this.firstUseDate,
    this.launchCount = 0,
    this.totalXp = 0,
    this.earnedBadges = const [],
    this.longestStreak = 0,
    this.lastActiveDate,
    this.perfectDaysThisWeek = 0,
  });

  UserSettings copyWith({
    bool? hasCompletedOnboarding,
    String? themeMode,
    String? dailyReminderTime,
    bool? reReminderEnabled,
    int? reReminderMinutes,
    List<String>? selectedGoals,
    bool? isPremium,
    DateTime? premiumExpiresAt,
    String? premiumPurchaseId,
    int? streakFreezeCount,
    DateTime? lastStreakFreezeUsed,
    List<String>? unlockedAchievements,
    DateTime? firstUseDate,
    int? launchCount,
    int? totalXp,
    List<String>? earnedBadges,
    int? longestStreak,
    DateTime? lastActiveDate,
    int? perfectDaysThisWeek,
  }) {
    return UserSettings(
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      themeMode: themeMode ?? this.themeMode,
      dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
      reReminderEnabled: reReminderEnabled ?? this.reReminderEnabled,
      reReminderMinutes: reReminderMinutes ?? this.reReminderMinutes,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiresAt: premiumExpiresAt ?? this.premiumExpiresAt,
      premiumPurchaseId: premiumPurchaseId ?? this.premiumPurchaseId,
      streakFreezeCount: streakFreezeCount ?? this.streakFreezeCount,
      lastStreakFreezeUsed: lastStreakFreezeUsed ?? this.lastStreakFreezeUsed,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      firstUseDate: firstUseDate ?? this.firstUseDate,
      launchCount: launchCount ?? this.launchCount,
      totalXp: totalXp ?? this.totalXp,
      earnedBadges: earnedBadges ?? this.earnedBadges,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      perfectDaysThisWeek: perfectDaysThisWeek ?? this.perfectDaysThisWeek,
    );
  }
}
