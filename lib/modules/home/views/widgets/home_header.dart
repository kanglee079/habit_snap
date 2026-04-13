import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/services/database_service.dart';
import '../../../spark/views/spark_detail_view.dart';
import '../../../spark/widgets/spark_character.dart';

class HomeHeader extends StatelessWidget {
  final String greeting;
  final String dateString;
  final int completedCount;
  final int totalCount;
  final double progress;

  const HomeHeader({
    super.key,
    required this.greeting,
    required this.dateString,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final onSurface = scheme.onSurface;
    final isAllDone = totalCount > 0 && completedCount == totalCount;

    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontSize: 28,
                          color: onSurface,
                        ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 4),
                  Text(
                    dateString,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: onSurface.withValues(alpha: 0.72),
                        ),
                  )
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 400.ms),
                ],
              ),
              // Spark 角色（可点击）
              GestureDetector(
                onTap: () => Get.to(() => const SparkDetailView()),
                child: SparkCharacter(
                  spark: DatabaseService.sparkService.getOrCreateSpark(),
                  size: 56,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingXl),
          Container(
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
                color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider,
              ),
            ),
            child: Row(
              children: [
                _buildProgressRing(context),
                const SizedBox(width: AppDimens.spacingLg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAllDone ? 'Amazing! All done! 🎉' : "Today's Progress",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: onSurface,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAllDone
                            ? 'Keep it up, see you tomorrow!'
                            : '$completedCount / $totalCount habits completed',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              color: onSurface.withValues(alpha: 0.72),
                            ),
                      ),
                      if (!isAllDone && totalCount > 0) ...[
                        const SizedBox(height: AppDimens.spacingMd),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: isDark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              scheme.primary,
                            ),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 500.ms)
              .slideY(begin: 0.1, end: 0),
        ],
      ),
    );
  }

  Widget _buildProgressRing(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              value: totalCount > 0 ? completedCount / totalCount : 0,
              strokeWidth: 6,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(
                totalCount > 0 && completedCount == totalCount
                    ? AppColors.success
                    : AppColors.primary,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            '${totalCount > 0 ? ((completedCount / totalCount) * 100).round() : 0}%',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
