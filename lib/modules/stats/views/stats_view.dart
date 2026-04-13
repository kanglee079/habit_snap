import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/achievements.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../controllers/app_controller.dart';
import '../controllers/stats_controller.dart';

class StatsView extends GetView<StatsController> {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Obx(() {
        final isLoading = controller.isLoading.value;
        final hasData = controller.hasData.value;

        // Hiển thị skeleton khi đang loading lần đầu
        if (isLoading && !hasData) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.spacingLg),
            physics: const NeverScrollableScrollPhysics(),
            child: _buildSkeletonContent(context),
          );
        }

        // Empty state
        if (!hasData) {
          return EmptyState(
            title: 'No data yet',
            subtitle: 'Add habits to see statistics',
            icon: Icons.bar_chart,
          );
        }

        // Nội dung chính
        return RefreshIndicator(
          onRefresh: () => controller.loadStats(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(AppDimens.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(context),
                const SizedBox(height: AppDimens.spacing2xl),
                _buildWeeklyChart(context),
                const SizedBox(height: AppDimens.spacing2xl),
                _buildAchievementsCard(context),
                const SizedBox(height: AppDimens.spacing2xl),
                _buildHabitStatsList(context),
                const SizedBox(height: AppDimens.spacing3xl),
              ],
            ),
          ),
        );
      }),
    );
  }

  /// Skeleton placeholder — hiển thị khi đang loading
  Widget _buildSkeletonContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.surface;
    final borderColor = isDark ? AppColors.darkSurfaceVariant : AppColors.divider;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overview cards skeleton
        Row(
          children: [
            Expanded(child: _skeletonCard(bgColor, borderColor)),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(child: _skeletonCard(bgColor, borderColor)),
          ],
        ),
        const SizedBox(height: AppDimens.spacingMd),
        Row(
          children: [
            Expanded(child: _skeletonCard(bgColor, borderColor)),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(child: _skeletonCard(bgColor, borderColor)),
          ],
        ),
        const SizedBox(height: AppDimens.spacing2xl),

        // Chart skeleton
        _skeletonSection(bgColor, borderColor, height: 300),
        const SizedBox(height: AppDimens.spacing2xl),

        // List skeleton
        _skeletonSection(bgColor, borderColor, height: 120),
        const SizedBox(height: AppDimens.spacingMd),
        _skeletonSection(bgColor, borderColor, height: 120),
        const SizedBox(height: AppDimens.spacingMd),
        _skeletonSection(bgColor, borderColor, height: 120),
      ],
    );
  }

  Widget _skeletonCard(Color bgColor, Color borderColor) {
    return Container(
      height: StatCard.defaultHeight,
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(height: 36, borderRadius: 8),
          const Spacer(),
          const SkeletonBox(height: 24, borderRadius: 6),
          const SizedBox(height: 6),
          SkeletonBox(
            height: 12,
            width: 80,
            borderRadius: 4,
          ),
        ],
      ),
    );
  }

  Widget _skeletonSection(Color bgColor, Color borderColor, {required double height}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(height: 18, width: 140, borderRadius: 6),
          const Spacer(),
          const SkeletonBox(height: 160, borderRadius: 8),
        ],
      ),
    );
  }

  // ---- Overview cards ----------------------------------------------------

  Widget _buildOverviewCards(BuildContext context) {
    final consistent = controller.mostConsistentHabit;
    final shortConsistent = consistent == '-' || consistent.isEmpty
        ? '—'
        : (consistent.length > 10 ? '${consistent.substring(0, 10)}…' : consistent);

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Obx(() => StatCard(
                title: 'Current Streak',
                value: '${controller.currentStreak.value} days',
                icon: Icons.local_fire_department,
                color: AppColors.accent,
              )),
            ),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: Obx(() => StatCard(
                title: 'Best Streak',
                value: '${controller.bestStreak.value} days',
                icon: Icons.emoji_events,
                color: AppColors.primary,
              )),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.spacingMd),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Obx(() => StatCard(
                title: 'Weekly Rate',
                value: '${(controller.weeklyRate.value * 100).round()}%',
                icon: Icons.trending_up,
                color: AppColors.success,
              )),
            ),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: StatCard(
                title: 'Most Consistent',
                value: shortConsistent,
                icon: Icons.star,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---- Weekly Chart -----------------------------------------------------

  Widget _buildWeeklyChart(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const fullDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Progress',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.textHighEmphasis),
              ),
              Obx(() {
                final rate = controller.weeklyRate.value;
                final color = rate >= 0.7 ? AppColors.success
                    : rate >= 0.4 ? AppColors.warning
                    : AppColors.error;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  ),
                  child: Text(
                    '${(rate * 100).round()}% this week',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: AppDimens.spacingLg),
          SizedBox(
            height: 200,
            child: Obx(() {
              final data = controller.weeklyData;
              final habits = controller.appController.habits;
              final now = DateTime.now();
              final weekStart = now.subtract(Duration(days: now.weekday - 1));

              if (data.isEmpty) {
                return const Center(child: Text('No data yet'));
              }

              return BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 1,
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) {
                        if (group.barRods.first.toY >= 0.7) return AppColors.success;
                        if (group.barRods.first.toY >= 0.4) return AppColors.warning;
                        if (group.barRods.first.toY > 0) return AppColors.error;
                        return isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant;
                      },
                      tooltipRoundedRadius: 10,
                      tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final dayName = fullDays[groupIndex];
                        final dayDate = weekStart.add(Duration(days: groupIndex));
                        final dateStr = '${dayDate.day}/${dayDate.month}';
                        final percent = (rod.toY * 100).round();
                        int completed = 0;
                        if (habits.isNotEmpty) {
                          completed = (rod.toY * habits.length).round().clamp(0, habits.length);
                        }
                        final label = habits.isEmpty
                            ? '$percent%'
                            : '$completed / ${habits.length} habits\n$percent%';
                        return BarTooltipItem(
                          '$dayName $dateStr\n$label',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12, height: 1.4),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < fullDays.length) {
                            final isToday = index == now.weekday - 1;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                fullDays[index],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                                  color: isToday ? AppColors.primary : context.textMediumEmphasis,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: 0.25,
                        getTitlesWidget: (value, meta) {
                          if (value == 0 || value == 0.5 || value == 1) {
                            return Text(
                              '${(value * 100).round()}%',
                              style: TextStyle(fontSize: 10, color: context.textMediumEmphasis),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 0.25,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: isDark
                          ? AppColors.darkSurfaceVariant.withValues(alpha: 0.5)
                          : AppColors.divider.withValues(alpha: 0.6),
                      strokeWidth: 1,
                    ),
                  ),
                  barGroups: List.generate(7, (index) {
                    final value = index < data.length ? data[index] : 0.0;
                    final barColor = value >= 0.7
                        ? AppColors.success
                        : value >= 0.4
                            ? AppColors.warning
                            : value > 0
                                ? AppColors.error.withValues(alpha: 0.7)
                                : isDark ? AppColors.darkSurfaceVariant : AppColors.divider;

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: value,
                          color: barColor,
                          width: 20,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 1,
                            color: isDark
                                ? AppColors.darkSurfaceVariant.withValues(alpha: 0.4)
                                : AppColors.divider.withValues(alpha: 0.3),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---- Achievements -----------------------------------------------------

  Widget _buildAchievementsCard(BuildContext context) {
    final appCtrl = AppController.to;
    final unlocked = appCtrl.unlockedAchievements;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => Get.toNamed('/achievements'),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.accent.withValues(alpha: 0.25), AppColors.vintageGold.withValues(alpha: 0.15)]
                : [AppColors.accent.withValues(alpha: 0.15), AppColors.accentLight.withValues(alpha: 0.1)],
          ),
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: const Icon(Icons.emoji_events, color: AppColors.accent, size: 26),
            ),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Achievements',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: scheme.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${unlocked.length} / ${Achievement.all.length} unlocked',
                    style: TextStyle(fontSize: 13, color: scheme.onSurface.withValues(alpha: 0.72)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  // ---- Habit stats list -------------------------------------------------

  Widget _buildHabitStatsList(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Habit Statistics',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: context.textHighEmphasis),
        ),
        const SizedBox(height: AppDimens.spacingMd),
        Obx(() {
          final stats = controller.habitStats;
          return Column(
            children: stats.map((stat) {
              final habit = stat['habit'] as dynamic;
              final rate = stat['rate'] as double;
              final streak = stat['streak'] as int;
              final completed = stat['completed'] as int;

              return Container(
                margin: const EdgeInsets.only(bottom: AppDimens.spacingMd),
                padding: const EdgeInsets.all(AppDimens.spacingLg),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Color(habit.colorValue).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: Center(child: Text(habit.icon, style: const TextStyle(fontSize: 22))),
                    ),
                    const SizedBox(width: AppDimens.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.title,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: context.textHighEmphasis),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$completed days | $streak day streak',
                            style: TextStyle(fontSize: 12, color: context.textMediumEmphasis),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${(rate * 100).round()}%',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(habit.colorValue)),
                        ),
                        const SizedBox(height: 2),
                        Text('Rate', style: TextStyle(fontSize: 11, color: context.textMediumEmphasis)),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}
