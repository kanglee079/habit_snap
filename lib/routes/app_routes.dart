import 'package:get/get.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/main/views/main_shell.dart';
import '../modules/habit/bindings/habit_binding.dart';
import '../modules/habit/views/habit_edit_view.dart';
import '../modules/premium/bindings/premium_binding.dart';
import '../modules/premium/views/premium_view.dart';
import '../modules/achievements/bindings/achievements_binding.dart';
import '../modules/achievements/views/achievements_view.dart';
import '../modules/gamification/bindings/gamification_binding.dart';
import '../modules/gamification/views/gamification_view.dart';
import '../modules/stats/bindings/stats_binding.dart';
import '../modules/stats/views/stats_view.dart';
import '../modules/calendar/bindings/calendar_binding.dart';
import '../modules/calendar/views/calendar_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/moments/bindings/moments_binding.dart';
import '../modules/moments/views/moments_view.dart';

class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String habitEdit = '/habit/edit';
  static const String premium = '/premium';
  static const String achievements = '/achievements';
  static const String gamification = '/gamification';
  static const String stats = '/stats';
  static const String calendar = '/calendar';
  static const String settings = '/settings';
  static const String moments = '/moments';
}

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainShell(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.habitEdit,
      page: () => const HabitEditView(),
      binding: HabitBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.premium,
      page: () => const PremiumView(),
      binding: PremiumBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.achievements,
      page: () => const AchievementsView(),
      binding: AchievementsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.gamification,
      page: () => const GamificationView(),
      binding: GamificationBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stats,
      page: () => const StatsView(),
      binding: StatsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.calendar,
      page: () => const CalendarView(),
      binding: CalendarBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.moments,
      page: () => const MomentsView(),
      binding: MomentsBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
