import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';
import '../../../controllers/app_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../core/constants/gamification.dart';
import '../../../core/services/gamification_service.dart';

class GamificationView extends StatelessWidget {
  const GamificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final appCtrl = AppController.to;
    final gam = GamificationService();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.vintageGold, AppColors.accentLight],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.emoji_events, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
            const Text('Achievements'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: ListenableBuilder(
        listenable: gam.profileListenable,
        builder: (context, _) {
          final profile = gam.profile;
          return ListView(
            padding: const EdgeInsets.all(AppDimens.spacingLg),
            children: [
              _buildLevelCard(context, profile),
              const SizedBox(height: AppDimens.spacingLg),
              _buildStatsRow(context, appCtrl, gam),
              const SizedBox(height: AppDimens.spacingLg),
              _buildBadgesSection(context, gam, profile),
              const SizedBox(height: AppDimens.spacingLg),
              _buildChallengesSection(context),
              const SizedBox(height: AppDimens.spacingLg),
              _buildStreakFreezeSection(context, appCtrl),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, GamificationProfile profile) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.darkSurface, AppColors.darkSurfaceVariant]
              : [AppColors.surface, AppColors.surfaceVariant],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        border: Border.all(
          color: AppColors.vintageGold.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.vintageGold, AppColors.accentLight],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.vintageGold.withValues(alpha: 0.3),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(profile.levelIcon, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: AppDimens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${profile.level}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.vintageGold,
                      ),
                    ),
                    Text(
                      profile.levelTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.vintageGold.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.totalXp} XP total',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.textMediumEmphasis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Next: ${XpConfig.levelTitle(profile.level + 1)}',
                    style: TextStyle(fontSize: 12, color: context.textMediumEmphasis),
                  ),
                  Text(
                    '${(profile.progressToNextLevel * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.vintageGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: profile.progressToNextLevel,
                  backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.vintageGold),
                  minHeight: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, AppController appCtrl, GamificationService gam) {
    return ListenableBuilder(
      listenable: gam.profileListenable,
      builder: (context, _) {
        final profile = gam.profile;
        return Row(
          children: [
            Expanded(child: _buildStatCard(context, icon: '🔥', value: '${appCtrl.getBestStreak()}', label: 'Best Streak', color: const Color(0xFFFF6B35))),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(child: _buildStatCard(context, icon: '✅', value: '${appCtrl.getTotalCompletedCount()}', label: 'Total Done', color: const Color(0xFF27AE60))),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(child: _buildStatCard(context, icon: profile.levelIcon, value: '${profile.level}', label: 'Level', color: AppColors.vintageGold)),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, {required String icon, required String value, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: context.textMediumEmphasis), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(BuildContext context, GamificationService gam, GamificationProfile profile) {
    final allBadges = [...gam.earnedBadges, ...gam.lockedBadges];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Badges', style: Theme.of(context).textTheme.titleLarge),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              ),
              child: Text('${gam.earnedBadges.length} / ${Badge.all.length}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.spacingMd),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.85),
          itemCount: allBadges.length,
          itemBuilder: (context, index) {
            final badge = allBadges[index];
            final isEarned = profile.earnedBadges.contains(badge.id);
            return _buildBadgeItem(context, badge, isEarned);
          },
        ),
      ],
    );
  }

  Widget _buildBadgeItem(BuildContext context, Badge badge, bool isEarned) {
    return GestureDetector(
      onTap: () => _showBadgeDetail(context, badge, isEarned),
      child: Column(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: isEarned ? badge.color.withValues(alpha: 0.15) : Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: isEarned ? badge.color : Colors.transparent, width: 2),
              boxShadow: isEarned ? [BoxShadow(color: badge.color.withValues(alpha: 0.3), blurRadius: 8, spreadRadius: 1)] : null,
            ),
            child: Center(
              child: isEarned
                  ? Text(badge.icon, style: const TextStyle(fontSize: 24))
                  : Icon(Icons.lock_outline, size: 22, color: context.textLowEmphasis),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            badge.name,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isEarned ? FontWeight.w600 : FontWeight.w400,
              color: isEarned ? context.textHighEmphasis : context.textLowEmphasis,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showBadgeDetail(BuildContext context, Badge badge, bool isEarned) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: isEarned ? badge.color.withValues(alpha: 0.15) : Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(color: isEarned ? badge.color : Colors.grey.shade300, width: 3),
              ),
              child: Center(
                child: isEarned ? Text(badge.icon, style: const TextStyle(fontSize: 36)) : Icon(Icons.lock_outline, size: 32, color: context.textLowEmphasis),
              ),
            ),
            const SizedBox(height: 16),
            Text(badge.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: isEarned ? badge.color : context.textHighEmphasis)),
            const SizedBox(height: 8),
            Text(badge.description, style: TextStyle(fontSize: 14, color: context.textMediumEmphasis), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: badge.rarity.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: Text(badge.rarity.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: badge.rarity.color)),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Get.back(), child: const Text('Close'))],
      ),
    );
  }

  Widget _buildChallengesSection(BuildContext context) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final challenges = WeeklyChallenge.generateForWeek(weekStart);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly Challenges', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppDimens.spacingXs),
        Text('Complete challenges to earn bonus XP!', style: TextStyle(fontSize: 13, color: context.textMediumEmphasis)),
        const SizedBox(height: AppDimens.spacingMd),
        ...challenges.map((c) => _buildChallengeCard(context, c)),
      ],
    );
  }

  Widget _buildChallengeCard(BuildContext context, WeeklyChallenge challenge) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.spacingMd),
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: challenge.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: challenge.color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: challenge.color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(challenge.icon, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: AppDimens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(challenge.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: context.textHighEmphasis)),
                Text(challenge.description, style: TextStyle(fontSize: 12, color: context.textMediumEmphasis)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 12, color: AppColors.vintageGold),
                    const SizedBox(width: 4),
                    Text('+${challenge.xpReward} XP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.vintageGold)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: challenge.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('${challenge.targetValue} ${challenge.targetUnit}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: challenge.color)),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakFreezeSection(BuildContext context, AppController appCtrl) {
    return Obx(() {
      final freezeCount = appCtrl.settings.value.streakFreezeCount;
      return Container(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          color: const Color(0xFF06B6D4).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(color: const Color(0xFF06B6D4).withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: const Color(0xFF06B6D4).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('🧊', style: TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Streak Freezes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.textHighEmphasis)),
                  Text('Protect your streak when you miss a day', style: TextStyle(fontSize: 12, color: context.textMediumEmphasis)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFF06B6D4).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
              child: Text('$freezeCount available', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF06B6D4))),
            ),
          ],
        ),
      );
    });
  }
}
