import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../controllers/app_controller.dart';
import '../../moments/controllers/moments_controller.dart';
import '../../moments/views/moments_view.dart';

class HomeController extends GetxController {
  final RxInt selectedTab = 0.obs;

  AppController get appController => AppController.to;

  @override
  void onInit() {
    super.onInit();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _checkOnboarding();
    });
  }

  void _checkOnboarding() {
    if (!appController.hasCompletedOnboarding) {
      Get.offAllNamed('/onboarding');
    }
  }

  void refreshData() {
    appController.refresh();
  }

  void completeHabit(String habitId) {
    final wasCompleted = appController.getTodayCompletedCount();
    appController.completeHabit(habitId);
    final nowCompleted = appController.getTodayCompletedCount();

    if (nowCompleted > wasCompleted) {
      HapticFeedback.mediumImpact();
      appController.triggerConfetti();

      // Open moment capture sheet after a short delay to let the completion animation play
      final habit = appController.habits.firstWhereOrNull((h) => h.id == habitId);
      if (habit != null) {
        Future.delayed(const Duration(milliseconds: 300), () {
          momentsCtrl.openCaptureSheet(habitId, habit.title);
        });
      }
    }
  }

  void skipHabit(String habitId) {
    appController.skipHabit(habitId);
  }

  void undoAction(String habitId) {
    appController.undoHabitAction(habitId);
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String getDateString() {
    final now = DateTime.now();
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    // weekday: 1 = Monday ... 7 = Sunday
    // But we want: 0 = Sunday ... 6 = Saturday
    // DateTime.weekday returns 1-7, so subtract 1 and use modulo
    final weekdayIndex = (now.weekday % 7);
    final dayName = weekdays[weekdayIndex];

    return '${months[now.month - 1]} ${now.day}, $dayName';
  }

  int getTodayCompleted() {
    return appController.getTodayCompletedCount();
  }

  int getTodayTotal() {
    return appController.getTodayTotalCount();
  }

  double getProgress() {
    return appController.getTodayCompletionRate();
  }

  bool get allCompleted {
    return getTodayTotal() > 0 && getTodayCompleted() == getTodayTotal();
  }

  /// 获取 MomentsController（通过 Get.find 而不是注册）
  MomentsController get momentsCtrl => Get.find<MomentsController>();

  /// 打开时刻捕获弹窗（在习惯完成后调用）
  void openMomentCapture(String habitId, String habitTitle) {
    // 确保 MomentsController 已注册
    if (!Get.isRegistered<MomentsController>()) {
      Get.put(MomentsController());
    }
    Get.find<MomentsController>().openCaptureSheet(habitId, habitTitle);
  }

  /// 导航到时刻画廊
  void goToMoments() {
    Get.to(() => const MomentsView());
  }
}