import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../core/services/gamification_service.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPremiumBanner(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Appearance'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildThemeSelector(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Notifications'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildNotificationSettings(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'AI Coach'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildAiCoachSection(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Progress & Rewards'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildGamificationSection(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Account'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildAccountSection(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'About'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildAboutSection(context),
            const SizedBox(height: AppDimens.spacing3xl),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBanner(BuildContext context) {
    return Obx(() {
      final isPremium = controller.appController.isPremium.value;
      
      if (isPremium) {
        return Container(
          padding: const EdgeInsets.all(AppDimens.spacingLg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.primaryLight,
              ],
            ),
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppDimens.spacingMd),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Premium Activated',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Thank you for your support!',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      
      return GestureDetector(
        onTap: () => Get.toNamed('/premium'),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.spacingLg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.accent,
                AppColors.accentLight,
              ],
            ),
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppDimens.spacingMd),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unlock Premium',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Unlimited habits + More',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.white,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: context.textMediumEmphasis,
      ),
    );
  }

  Widget _buildThemeSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurfaceVariant
              : AppColors.divider,
        ),
      ),
      child: Obx(() {
        return Row(
          children: [
            _buildThemeOption('Light', 'light', Icons.light_mode),
            const SizedBox(width: AppDimens.spacingSm),
            _buildThemeOption('Dark', 'dark', Icons.dark_mode),
            const SizedBox(width: AppDimens.spacingSm),
            _buildThemeOption('System', 'system', Icons.settings_brightness),
          ],
        );
      }),
    );
  }

  Widget _buildThemeOption(String label, String value, IconData icon) {
    final isSelected = controller.currentThemeMode == value;
    
    return Expanded(
      child: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          final muted = context.textMediumEmphasis;
          return GestureDetector(
            onTap: () => controller.setThemeMode(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                vertical: AppDimens.spacingMd,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? scheme.primary.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                border: Border.all(
                  color: isSelected ? scheme.primary : Colors.transparent,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    icon,
                    color: isSelected ? scheme.primary : muted,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? scheme.primary : muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationSettings(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
        ),
      ),
      child: Column(
        children: [
          Obx(() => _buildSettingsTile(
            context,
            icon: Icons.notifications_outlined,
            title: 'Daily Reminder',
            trailing: Switch.adaptive(
              value: controller.notificationsEnabled.value,
              onChanged: controller.toggleNotifications,
              activeTrackColor: AppColors.primary,
            ),
            isDark: isDark,
          )),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          Obx(() => _buildSettingsTile(
            context,
            icon: Icons.access_time,
            title: 'Reminder Time',
            trailing: GestureDetector(
              onTap: () => _selectTime(context),
              child: Text(
                controller.reminderTime.value,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            isDark: isDark,
          )),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          Obx(() => _buildSettingsTile(
            context,
            icon: Icons.repeat,
            title: 'Follow-up Reminder',
            trailing: Switch.adaptive(
              value: controller.reReminderEnabled.value,
              onChanged: controller.toggleReReminder,
              activeTrackColor: AppColors.primary,
            ),
            isDark: isDark,
          )),
        ],
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
        ),
      ),
      child: Column(
        children: [
          _buildSettingsTile(
            context,
            icon: Icons.restore,
            title: 'Restore Purchases',
            onTap: controller.restorePurchases,
            isDark: isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          _buildSettingsTile(
            context,
            icon: Icons.refresh,
            title: 'Reset Onboarding',
            onTap: () => _showResetDialog(context),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
        ),
      ),
      child: Column(
        children: [
          _buildSettingsTile(
            context,
            icon: Icons.description_outlined,
            title: 'Privacy Policy',
            onTap: controller.openPrivacyPolicy,
            isDark: isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          _buildSettingsTile(
            context,
            icon: Icons.article_outlined,
            title: 'Terms of Service',
            onTap: controller.openTermsOfService,
            isDark: isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          _buildSettingsTile(
            context,
            icon: Icons.share_outlined,
            title: 'Share HabitSnap',
            onTap: controller.shareApp,
            isDark: isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          _buildSettingsTile(
            context,
            icon: Icons.star_outline,
            title: 'Rate HabitSnap',
            onTap: controller.rateApp,
            isDark: isDark,
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
          ),
          _buildSettingsTile(
            context,
            icon: Icons.info_outline,
            title: 'Version',
            trailing: Obx(
              () => Text(
                controller.appVersion.value.isEmpty
                    ? '…'
                    : controller.appVersion.value,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.58),
                ),
              ),
            ),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    required bool isDark,
  }) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      trailing: trailing ??
          (onTap != null
              ? Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
                )
              : null),
      onTap: onTap,
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final parts = controller.reminderTime.value.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null) {
      final time =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      controller.setReminderTime(time);
    }
  }

  Widget _buildAiCoachSection(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed('/ai-coach'),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spacingMd),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.vintageGold.withValues(alpha: 0.15),
              AppColors.accent.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(
            color: AppColors.vintageGold.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.vintageGold.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.vintageGold, size: 22),
            ),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask AI Coach',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.textHighEmphasis,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Get personalized habit advice • 100% offline',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textMediumEmphasis,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.vintageGold),
          ],
        ),
      ),
    );
  }

  Widget _buildGamificationSection(BuildContext context) {
    return ListenableBuilder(
      listenable: GamificationService().profileListenable,
      builder: (context, _) {
        final gam = GamificationService().profile;
        return GestureDetector(
          onTap: () => Get.toNamed('/gamification'),
          child: Container(
            padding: const EdgeInsets.all(AppDimens.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.vintageGold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              border: Border.all(
                color: AppColors.vintageGold.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.vintageGold, AppColors.accentLight],
                    ),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: Center(
                    child: Text(gam.levelIcon, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: AppDimens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level ${gam.level} — ${gam.levelTitle}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: context.textHighEmphasis,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${gam.totalXp} XP • ${GamificationService().earnedBadges.length} badges',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textMediumEmphasis,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: gam.progressToNextLevel,
                          backgroundColor: AppColors.divider,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.vintageGold),
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.chevron_right, color: AppColors.vintageGold),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showResetDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset Onboarding'),
        content: const Text('This will clear all your habit data and restart the onboarding. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.resetOnboarding();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
