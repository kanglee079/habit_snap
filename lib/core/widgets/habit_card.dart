import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class HabitCard extends StatelessWidget {
  final String title;
  final String icon;
  final Color color;
  final String? reminderTime;
  final String status;
  final int streak;
  final double score;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;
  final VoidCallback? onTap;
  final VoidCallback? onUndo;

  const HabitCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    this.reminderTime,
    required this.status,
    this.streak = 0,
    this.score = 0.0,
    this.onComplete,
    this.onSkip,
    this.onTap,
    this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = scheme.onSurface;
    final muted = onSurface.withValues(alpha: 0.55);

    final isCompleted = status == 'completed';
    final isSkipped = status == 'skipped';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppDimens.radiusXl),
          border: Border.all(
            color: isCompleted
                ? color.withValues(alpha: 0.35)
                : scheme.outline.withValues(alpha: isDark ? 0.45 : 0.65),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
              blurRadius: isCompleted ? 14 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: Center(
                    child: Text(
                      icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: isCompleted ? muted : onSurface,
                        ),
                      ),
                      if (reminderTime != null) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 12, color: muted),
                            const SizedBox(width: 4),
                            Text(
                              reminderTime!,
                              style: TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (streak > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingSm,
                      vertical: AppDimens.spacingXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: 14,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '$streak',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            // 习惯评分进度条 — 根据 score 显示进度
            if (score > 0) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.insights, size: 12, color: Color(0xFF66BB6A)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 3,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation(_scoreColor(score)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${score.round()}%',
                    style: TextStyle(
                      fontSize: 9,
                      color: _scoreColor(score),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
            if (!isCompleted && !isSkipped) ...[
              const SizedBox(height: AppDimens.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onComplete,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius:
                              BorderRadius.circular(AppDimens.radiusMd),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'Done',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingSm),
                  GestureDetector(
                    onTap: onSkip,
                    child: Container(
                      height: 44,
                      width: 72,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius:
                            BorderRadius.circular(AppDimens.radiusMd),
                        border: Border.all(
                          color: scheme.outline.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: onSurface.withValues(alpha: 0.75),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (isCompleted) ...[
              const SizedBox(height: AppDimens.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onUndo,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.undo, color: AppColors.warning, size: 16),
                            const SizedBox(width: 6),
                            const Text(
                              'Undo',
                              style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingSm),
                  Container(
                    height: 44,
                    width: 80,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                        const SizedBox(width: 4),
                        const Text(
                          'Done',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ] else if (isSkipped) ...[
              const SizedBox(height: AppDimens.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onUndo,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: muted.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.undo, color: muted, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Undo',
                              style: TextStyle(
                                color: muted,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingSm),
                  Container(
                    height: 44,
                    width: 80,
                    decoration: BoxDecoration(
                      color: muted.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.skip_next, color: muted, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Skipped',
                          style: TextStyle(
                            color: muted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 根据分数返回颜色：绿色(>=80)、橙色(>=50)、红色(<50)
  Color _scoreColor(double score) {
    if (score >= 80) return const Color(0xFF4CAF50);
    if (score >= 50) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }
}
