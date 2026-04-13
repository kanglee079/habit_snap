import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6B3D30);
  static const Color primaryLight = Color(0xFF8B5A4A);
  static const Color primaryDark = Color(0xFF4A2820);

  static const Color secondary = Color(0xFF4A5D4A);
  static const Color secondaryLight = Color(0xFF6B7D6B);

  static const Color accent = Color(0xFFB8956A);
  static const Color accentLight = Color(0xFFD4B896);

  static const Color background = Color(0xFFF4EBDC);
  static const Color surface = Color(0xFFFFFBF5);
  static const Color surfaceVariant = Color(0xFFEDE3D4);

  static const Color textPrimary = Color(0xFF2C1810);
  static const Color textSecondary = Color(0xFF5C4A3D);
  static const Color textTertiary = Color(0xFF8B7355);

  static const Color success = Color(0xFF5D7A5D);
  static const Color warning = Color(0xFFC9A227);
  static const Color error = Color(0xFF9B3B3B);
  static const Color info = Color(0xFF5B6B8C);

  static const Color divider = Color(0xFFD4C4B0);
  static const Color border = Color(0xFFC4B09A);

  static const List<Color> habitColors = [
    Color(0xFF6B3D30),
    Color(0xFF4A5D4A),
    Color(0xFF8B6914),
    Color(0xFF6B4C7A),
    Color(0xFF3D5A6B),
    Color(0xFF7A4A4A),
    Color(0xFF5B6B8C),
    Color(0xFF8B5A3C),
    Color(0xFF4A6741),
    Color(0xFF6B5B4A),
  ];

  static const Color darkBackground = Color(0xFF1C1612);
  static const Color darkSurface = Color(0xFF2A221C);
  static const Color darkSurfaceVariant = Color(0xFF3D342C);
  static const Color darkTextPrimary = Color(0xFFF5EBDD);
  static const Color darkTextSecondary = Color(0xFFC9B8A3);
  static const Color darkTextTertiary = Color(0xFF9A8B78);

  static const Color vintageGold = Color(0xFFC4A35A);
  static const Color vintageInk = Color(0xFF2C1810);
}

class AppDimens {
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 999.0;

  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 24.0;
  static const double spacing2xl = 32.0;
  static const double spacing3xl = 48.0;

  static const double iconSm = 16.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;

  static const double buttonHeight = 56.0;
  static const double buttonHeightSm = 44.0;
  static const double inputHeight = 52.0;
  static const double cardElevation = 0.0;
}

class AppStrings {
  static const String appName = 'HabitSnap';
  static const String appTagline = '3 tiny habits, stay consistent';

  static const String onboardingTitle = 'Welcome to HabitSnap';
  static const String onboardingSubtitle = 'Build good habits, start today';

  static const String selectGoals = 'Choose Your Goals';
  static const String selectGoalsSubtitle = "We'll recommend habits for you";

  static const String chooseHabits = 'Choose Your Habits';
  static const String chooseHabitsSubtitle = 'Just 3 habits to complete daily';

  static const String setReminders = 'Set Reminders';
  static const String setRemindersSubtitle = "We'll remind you on time";

  static const String getStarted = 'Get Started';

  static const String today = 'Today';
  static const String habits = 'Habits';
  static const String stats = 'Stats';
  static const String calendar = 'Calendar';
  static const String settings = 'Settings';

  static const String completed = 'Completed';
  static const String skipped = 'Skipped';
  static const String pending = 'Pending';
  static const String done = 'Done';
  static const String skip = 'Skip';

  static const String streak = 'Streak';
  static const String bestStreak = 'Best Streak';
  static const String completionRate = 'Completion Rate';
  static const String thisWeek = 'This Week';

  static const String premium = 'Premium';
  static const String premiumFeatures = 'Premium Features';
  static const String unlockPremium = 'Unlock Premium';

  static const String monthly = 'Monthly';
  static const String yearly = 'Yearly';
  static const String lifetime = 'Lifetime';

  static const String maxHabitsReached = 'Free plan: max 3 habits';
  static const String upgradeToUnlimited = 'Upgrade to add more habits';
}
