import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme_ext.dart';
import '../../controllers/onboarding_controller.dart';

class ReminderPage extends GetView<OnboardingController> {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final onSurface = context.textHighEmphasis;
    final muted = context.textMediumEmphasis;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimens.spacingXl),
          Text(
            'Set Reminders',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: onSurface),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimens.spacingSm),
          Text(
            "We'll remind you on time",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: muted,
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: AppDimens.spacing3xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimens.spacing2xl),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primaryLight,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.notifications_active,
                  size: 48,
                  color: Colors.white,
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: const Duration(seconds: 1)),
                const SizedBox(height: AppDimens.spacingLg),
                Obx(() {
                  final parts = controller.reminderTime.value.split(':');
                  final hour = int.tryParse(parts[0]) ?? 9;
                  final minute = int.tryParse(parts[1]) ?? 0;
                  final period = hour >= 12 ? 'PM' : 'AM';
                  final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
                  
                  return Text(
                    '$displayHour:${minute.toString().padLeft(2, '0')} $period',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  );
                }),
                const SizedBox(height: AppDimens.spacingSm),
                const Text(
                  'Daily reminder',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 500.ms)
              .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
          const SizedBox(height: AppDimens.spacing2xl),
          Obx(() {
            return GestureDetector(
              onTap: controller.selectTime,
              child: Container(
                padding: const EdgeInsets.all(AppDimens.spacingLg),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(color: context.outlineSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: Icon(
                        Icons.access_time,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppDimens.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reminder Time',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: onSurface,
                            ),
                          ),
                          Text(
                            'Tap to change',
                            style: TextStyle(
                              fontSize: 13,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      controller.reminderTime.value,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppDimens.spacingSm),
                    Icon(
                      Icons.chevron_right,
                      color: context.textLowEmphasis,
                    ),
                  ],
                ),
              ),
            );
          })
              .animate()
              .fadeIn(delay: 400.ms, duration: 400.ms)
              .slideX(begin: 0.1, end: 0),
          const SizedBox(height: AppDimens.spacing2xl),
          Container(
            padding: const EdgeInsets.all(AppDimens.spacingLg),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: AppColors.info,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppDimens.spacingMd),
                Expanded(
                  child: Text(
                    'You can change reminder time in settings anytime',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.info.withValues(alpha: 0.95)
                          : AppColors.info,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 400.ms),
        ],
      ),
    );
  }
}
