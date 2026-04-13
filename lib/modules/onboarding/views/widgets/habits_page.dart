import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme_ext.dart';
import '../../controllers/onboarding_controller.dart';

class HabitsPage extends GetView<OnboardingController> {
  const HabitsPage({super.key});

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
            'Choose Your Habits',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: onSurface),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimens.spacingSm),
          Text(
            'Pick up to 3 habits, or create your own!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: muted),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: AppDimens.spacingLg),
          Obx(() {
            final done = controller.selectedHabitIds.length == 3;
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.spacingMd,
                vertical: AppDimens.spacingSm,
              ),
              decoration: BoxDecoration(
                color: done
                    ? AppColors.success.withValues(alpha: 0.2)
                    : scheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                border: Border.all(
                  color: done
                      ? AppColors.success.withValues(alpha: 0.55)
                      : scheme.primary.withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                '${controller.selectedHabitIds.length}/3 habits selected',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: done ? AppColors.success : scheme.primary,
                ),
              ),
            );
          }),
          const SizedBox(height: AppDimens.spacingXl),
          // Custom habit card
          _buildCustomHabitCard(context, scheme, onSurface),
          const SizedBox(height: AppDimens.spacingMd),
          // Habits list — react to goal/habit selection changes
          Obx(() {
            // Build habits list from reactive state (not method call)
            final goals = controller.selectedGoals.toList();
            final habits = goals.isEmpty
                ? controller.suggestedHabits
                : controller.suggestedHabits;
            return Column(
              children: habits.asMap().entries.map((entry) {
                final index = entry.key;
                final habit = entry.value;
                final isSelected =
                    controller.isHabitSelected(habit['id'] as String);
                final isPremium = habit['isPremium'] as bool? ?? false;
                final accent = Color(habit['colorValue'] as int);

                final titleColor = isSelected ? scheme.primary : onSurface;
                final borderColor = isSelected
                    ? scheme.primary
                    : context.outlineSubtle;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppDimens.spacingMd),
                  child: GestureDetector(
                    onTap: isSelected
                        ? () => controller.toggleHabit(habit['id'] as String)
                        : (controller.selectedHabitIds.length < 3
                            ? () =>
                                controller.toggleHabit(habit['id'] as String)
                            : null),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(AppDimens.spacingLg),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.primary.withValues(alpha: 0.12)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                        border: Border.all(
                          color: borderColor,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? 0.18
                                  : 0.06,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.22),
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusMd),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                habit['icon'] as String,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppDimens.spacingMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        habit['title'] as String,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: titleColor,
                                          height: 1.25,
                                        ),
                                      ),
                                    ),
                                    if (isPremium) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentLight
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.workspace_premium,
                                              size: 10,
                                              color: AppColors.accentLight,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              'Premium',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: AppColors.accentLight,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? scheme.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? scheme.primary
                                    : context.outlineSubtle,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    size: 16,
                                    color: scheme.onPrimary,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 100 + index * 60),
                        duration: 400.ms,
                      )
                      .slideX(begin: 0.05, end: 0),
                );
              }              ).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCustomHabitCard(BuildContext context, dynamic scheme, Color onSurface) {
    return GestureDetector(
      onTap: () => _showCustomHabitDialog(context, scheme),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(
            color: context.outlineSubtle,
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.06,
              ),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: Center(
                child: Icon(
                  Icons.edit_outlined,
                  size: 24,
                  color: scheme.primary,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create Custom Habit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Write your own habit in your own words',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.textMediumEmphasis,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: context.textLowEmphasis,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 100), duration: 400.ms)
        .slideX(begin: 0.05, end: 0);
  }

  void _showCustomHabitDialog(BuildContext context, dynamic scheme) {
    final textController = TextEditingController();
    String selectedIcon = '✨';
    int selectedColor = 0xFF6366F1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: EdgeInsets.fromLTRB(
            20, 20, 20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.outlineSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Create Your Own Habit',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: context.textHighEmphasis,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Describe the habit you want to build in your own words',
                  style: TextStyle(
                    fontSize: 14,
                    color: context.textMediumEmphasis,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: textController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 50,
                  decoration: InputDecoration(
                    hintText: 'e.g., Practice gratitude for 5 min',
                    filled: true,
                    fillColor: context.textHighEmphasis.withValues(alpha: 0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose an icon',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.textMediumEmphasis,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['✨', '🎯', '💪', '🌱', '🔥', '📝', '🧘', '💧', '🌙', '📚', '🏃', '🎨'].map((icon) {
                    final isSelected = selectedIcon == icon;
                    return GestureDetector(
                      onTap: () => setSheetState(() => selectedIcon = icon),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Color(selectedColor).withValues(alpha: 0.2)
                              : Theme.of(ctx).cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Color(selectedColor) : context.outlineSubtle,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(icon, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose a color',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.textMediumEmphasis,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    0xFF6366F1, 0xFF06B6D4, 0xFF10B981,
                    0xFFF59E0B, 0xFFEF4444, 0xFFEC4899,
                    0xFF8B5CF6, 0xFF14B8A6, 0xFFF97316,
                  ].map((color) {
                    final isSelected = selectedColor == color;
                    return GestureDetector(
                      onTap: () => setSheetState(() => selectedColor = color),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [BoxShadow(color: Color(color).withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 2)]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          final name = textController.text.trim();
                          if (name.isEmpty) return;
                          controller.addCustomHabit(
                            name: name,
                            icon: selectedIcon,
                            colorValue: selectedColor,
                          );
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(selectedColor),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Add Habit', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
