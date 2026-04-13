import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../controllers/app_controller.dart';
import '../../../core/constants/legal_urls.dart';
import '../../../data/services/notification_service.dart';
import '../../../data/services/iap_service.dart';

class SettingsController extends GetxController {
  final RxBool notificationsEnabled = true.obs;
  final RxString reminderTime = '09:00'.obs;
  final RxBool reReminderEnabled = false.obs;
  final RxInt reReminderMinutes = 60.obs;
  final RxString appVersion = ''.obs;

  AppController get appController => AppController.to;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    appVersion.value = '${info.version} (${info.buildNumber})';
  }

  Future<void> openPrivacyPolicy() async {
    await launchUrl(
      Uri.parse(LegalUrls.privacyPolicy),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> openTermsOfService() async {
    await launchUrl(
      Uri.parse(LegalUrls.termsOfService),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> shareApp() async {
    await Share.share(
      'HabitSnap — build 3 tiny habits and stay consistent.\n${LegalUrls.appStoreListing}',
      subject: 'HabitSnap',
    );
  }

  Future<void> rateApp() async {
    await launchUrl(
      Uri.parse(LegalUrls.appStoreListing),
      mode: LaunchMode.externalApplication,
    );
  }

  void _loadSettings() {
    final settings = appController.settings.value;
    reminderTime.value = settings.dailyReminderTime;
    reReminderEnabled.value = settings.reReminderEnabled;
    reReminderMinutes.value = settings.reReminderMinutes;
  }

  Future<void> setThemeMode(String mode) async {
    await appController.setThemeMode(mode);
  }

  String get currentThemeMode => appController.settings.value.themeMode;

  Future<void> setReminderTime(String time) async {
    reminderTime.value = time;
    final settings = appController.settings.value.copyWith(
      dailyReminderTime: time,
    );
    await appController.updateSettings(settings);
    
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = int.tryParse(parts[1]) ?? 0;
    
    await NotificationService.cancelNotification(1);
    await NotificationService.scheduleDailyReminder(
      id: 1,
      title: 'HabitSnap',
      body: "Don't forget your habits today!",
      hour: hour,
      minute: minute,
    );
  }

  Future<void> toggleReReminder(bool enabled) async {
    reReminderEnabled.value = enabled;
    final settings = appController.settings.value.copyWith(
      reReminderEnabled: enabled,
    );
    await appController.updateSettings(settings);
    
    if (enabled) {
      final parts = reminderTime.value.split(':');
      final hour = int.tryParse(parts[0]) ?? 9;
      final minute = (int.tryParse(parts[1]) ?? 0) + 1;
      
      await NotificationService.scheduleReReminder(
        id: 1,
        title: 'HabitSnap',
        body: 'Some habits are still pending, check in now!',
        hour: hour,
        minute: minute >= 60 ? 0 : minute,
      );
    } else {
      await NotificationService.cancelNotification(1001);
    }
  }

  Future<void> toggleNotifications(bool enabled) async {
    notificationsEnabled.value = enabled;

    if (enabled) {
      await NotificationService.requestPermission();
      final parts = reminderTime.value.split(':');
      final hour = int.tryParse(parts[0]) ?? 9;
      final minute = int.tryParse(parts[1]) ?? 0;

      await NotificationService.scheduleDailyReminder(
        id: 1,
        title: 'HabitSnap',
        body: "Don't forget your habits today!",
        hour: hour,
        minute: minute,
      );
      // Sync lại thông báo cá nhân cho mỗi habit
      await NotificationService.syncAllHabitReminders(appController.habits);
    } else {
      await NotificationService.cancelAllNotifications();
    }
  }

  Future<void> resetOnboarding() async {
    final settings = appController.settings.value.copyWith(
      hasCompletedOnboarding: false,
    );
    await appController.updateSettings(settings);
    Get.offAllNamed('/onboarding');
  }

  Future<void> restorePurchases() async {
    try {
      final restored = await IAPService.restorePurchases();
      
      if (restored) {
        await appController.activatePremium(IAPService.activeProductId ?? 'lifetime');
        Get.snackbar(
          'Restored',
          'Your premium is now active',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'No purchases found',
          'Contact support if you need help',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Restore failed',
        'Please try again later',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
