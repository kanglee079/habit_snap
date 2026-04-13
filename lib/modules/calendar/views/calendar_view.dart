import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../data/models/models.dart';
import '../controllers/calendar_controller.dart';

class CalendarView extends GetView<CalendarController> {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Column(
        children: [
          // Calendar rebuilds when focusedDate hoặc monthLogs thay đổi
          _buildCalendar(context),
          const Divider(height: 1),
          Expanded(child: _buildSelectedDayDetails(context)),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Obx để calendar rebuild khi focusedDate hoặc monthLogs thay đổi
    return Obx(() {
      final focused = controller.focusedDate.value;
      final selected = controller.selectedDate.value;
      final monthLogs = controller.monthLogs;

      return Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
        ),
        child: TableCalendar(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: focused,
          selectedDayPredicate: (day) =>
              isSameDay(selected, day),
          onDaySelected: (selDay, focDay) {
            controller.selectDate(selDay);
            controller.changeFocusedDate(focDay);
          },
          onPageChanged: (focDay) => controller.changeFocusedDate(focDay),
          calendarFormat: CalendarFormat.week,
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
            leftChevronIcon: Icon(Icons.chevron_left, color: scheme.onSurface.withValues(alpha: 0.72)),
            rightChevronIcon: Icon(Icons.chevron_right, color: scheme.onSurface.withValues(alpha: 0.72)),
          ),
          calendarStyle: CalendarStyle(
            outsideDaysVisible: false,
            todayDecoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            todayTextStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
            selectedDecoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            defaultTextStyle: TextStyle(color: scheme.onSurface),
            weekendTextStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.78)),
            markerDecoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
            markersMaxCount: 1,
            markerSize: 6,
            markerMargin: const EdgeInsets.symmetric(horizontal: 1),
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, date, events) {
              final normalizedDate = DateTime(date.year, date.month, date.day);
              final logs = monthLogs[normalizedDate] ?? [];
              final habits = controller.appController.habits;

              if (habits.isEmpty || logs.isEmpty) return null;

              final completed = logs.where((l) => l.status == HabitLog.statusCompleted).length;
              if (completed == 0) return null;

              final isFull = completed >= habits.length;
              return Positioned(
                bottom: 1,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isFull ? AppColors.success : AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onSurface.withValues(alpha: 0.72)),
            weekendStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onSurface.withValues(alpha: 0.72)),
          ),
        ),
      );
    });
  }

  Widget _buildSelectedDayDetails(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Obx để list rebuild khi selectedDayHabits thay đổi
    return Obx(() {
      final selectedDay = controller.selectedDate.value;
      final dayHabits = controller.selectedDayHabits;
      final completedCount = dayHabits.where((h) => h['status'] == HabitLog.statusCompleted).length;
      final totalCount = dayHabits.length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.spacingLg,
              AppDimens.spacingMd,
              AppDimens.spacingLg,
              AppDimens.spacingSm,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.spacingMd,
                    vertical: AppDimens.spacingSm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: Text(
                    _formatDayHeader(selectedDay),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ),
                const Spacer(),
                Text(
                  '$completedCount/$totalCount',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textMediumEmphasis),
                ),
                const SizedBox(width: 4),
                Text('completed', style: TextStyle(fontSize: 12, color: context.textLowEmphasis)),
              ],
            ),
          ),

          // Habit list
          Expanded(
            child: dayHabits.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_available, size: 48, color: context.textLowEmphasis),
                        const SizedBox(height: AppDimens.spacingMd),
                        Text('No habits recorded', style: TextStyle(color: context.textLowEmphasis, fontSize: 14)),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingLg,
                      vertical: AppDimens.spacingSm,
                    ),
                    itemCount: dayHabits.length,
                    itemBuilder: (context, index) {
                      final item = dayHabits[index];
                      final habit = item['habit'] as Habit;
                      final status = item['status'] as String;
                      final isCompleted = status == HabitLog.statusCompleted;
                      final isSkipped = status == HabitLog.statusSkipped;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppDimens.spacingSm),
                        child: _HabitDayCard(
                          habit: habit,
                          isCompleted: isCompleted,
                          isSkipped: isSkipped,
                          isDark: isDark,
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  String _formatDayHeader(DateTime date) {
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day} · ${weekdays[date.weekday % 7]}';
  }
}

class _HabitDayCard extends StatelessWidget {
  final Habit habit;
  final bool isCompleted;
  final bool isSkipped;
  final bool isDark;

  const _HabitDayCard({
    required this.habit,
    required this.isCompleted,
    required this.isSkipped,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isCompleted
        ? AppColors.success
        : isSkipped
            ? AppColors.textTertiary
            : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: isDark ? AppColors.darkSurfaceVariant : AppColors.divider),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Color(habit.colorValue).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: Center(child: Text(habit.icon, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: AppDimens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isCompleted || isSkipped ? context.textLowEmphasis : context.textHighEmphasis,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (habit.note != null && habit.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      habit.note!,
                      style: TextStyle(fontSize: 12, color: context.textLowEmphasis),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCompleted)
                  const Icon(Icons.check, size: 12, color: AppColors.success),
                if (isSkipped)
                  const Icon(Icons.remove, size: 12, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(
                  isCompleted ? 'Done' : isSkipped ? 'Skipped' : 'Pending',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
