import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/achievements.dart';
import '../../../controllers/app_controller.dart';
import '../../../core/theme/theme_ext.dart';

class AchievementsView extends StatelessWidget {
  const AchievementsView({super.key});

  @override
  Widget build(BuildContext context) {
    final appCtrl = AppController.to;
    final unlocked = appCtrl.unlockedAchievements;
    final locked = appCtrl.lockedAchievements;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => _buildProgressHeader(context, appCtrl)),
            const SizedBox(height: AppDimens.spacing2xl),
            if (unlocked.isNotEmpty) ...[
              Text('Unlocked', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.textHighEmphasis)),
              const SizedBox(height: AppDimens.spacingMd),
              ...unlocked.map((a) => _buildAchievementCard(context, a, true)),
              const SizedBox(height: AppDimens.spacing2xl),
            ],
            Text('Locked', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.textMediumEmphasis)),
            const SizedBox(height: AppDimens.spacingMd),
            ...locked.map((a) => _buildAchievementCard(context, a, false)),
            const SizedBox(height: AppDimens.spacing3xl),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressHeader(BuildContext context, AppController appCtrl) {
    final unlocked = appCtrl.unlockedAchievements.length;
    final total = Achievement.all.length;
    final progress = unlocked / total;

    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.white, size: 28),
              const SizedBox(width: AppDimens.spacingMd),
              Text(
                '$unlocked / $total Achievements',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(BuildContext context, Achievement achievement, bool isUnlocked) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.spacingMd),
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(
          color: isUnlocked
              ? achievement.color.withValues(alpha: 0.5)
              : isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? achievement.color.withValues(alpha: 0.15)
                  : (isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Icon(
              achievement.icon,
              color: isUnlocked
                  ? achievement.color
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              size: 26,
            ),
          ),
          const SizedBox(width: AppDimens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isUnlocked
                        ? context.textHighEmphasis
                        : context.textMediumEmphasis,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textLowEmphasis,
                  ),
                ),
              ],
            ),
          ),
          if (isUnlocked)
            Icon(Icons.check_circle, color: achievement.color, size: 24),
          if (!isUnlocked)
            Icon(Icons.lock_outline, color: context.textLowEmphasis, size: 22),
        ],
      ),
    );
  }
}
