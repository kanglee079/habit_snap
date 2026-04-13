import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/habit_templates.dart';
import '../../controllers/onboarding_controller.dart';

class GoalsPage extends GetView<OnboardingController> {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onSurface = scheme.onSurface;
    final onSurfaceMuted = onSurface.withValues(alpha: 0.78);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimens.spacingXl),
          Text(
            'Choose Your Goals',
            style: Theme.of(context).textTheme.displayMedium,
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimens.spacingSm),
          Text(
            "We'll recommend habits for you",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: onSurfaceMuted,
                ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: AppDimens.spacing3xl),
          ...GoalOptions.all.asMap().entries.map((entry) {
            final index = entry.key;
            final goal = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.spacingMd),
              child: Obx(() {
                final isSelected = controller.selectedGoals.contains(goal.id);
                return GestureDetector(
                  onTap: () => controller.toggleGoal(goal.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(AppDimens.spacingLg),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? scheme.primary.withValues(alpha: 0.14)
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      border: Border.all(
                        color: isSelected
                            ? scheme.primary
                            : scheme.outline.withValues(alpha: 0.55),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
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
                            color: isSelected
                                ? scheme.primary.withValues(alpha: 0.22)
                                : scheme.surfaceContainerHighest,
                            borderRadius:
                                BorderRadius.circular(AppDimens.radiusMd),
                          ),
                          child: Center(
                            child: Text(
                              goal.icon,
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
                                goal.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.fontFamily,
                                  color: isSelected
                                      ? scheme.primary
                                      : onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                goal.description,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.35,
                                  color: onSurfaceMuted,
                                  fontFamily: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.fontFamily,
                                ),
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
                            color: isSelected ? scheme.primary : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? scheme.primary
                                  : scheme.outline.withValues(alpha: 0.8),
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
                  )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 100 + index * 80),
                        duration: 400.ms,
                      )
                      .slideX(begin: 0.1, end: 0),
                );
              }),
            );
          }),
          const SizedBox(height: AppDimens.spacingMd),
          Obx(() => Center(
                child: Text(
                  '${controller.selectedGoals.length} goal${controller.selectedGoals.length != 1 ? 's' : ''} selected',
                  style: TextStyle(
                    fontSize: 14,
                    color: controller.selectedGoals.isEmpty
                        ? onSurface.withValues(alpha: 0.45)
                        : scheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
