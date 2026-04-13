import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/buttons.dart';
import '../controllers/onboarding_controller.dart';
import 'widgets/welcome_page.dart';
import 'widgets/goals_page.dart';
import 'widgets/habits_page.dart';
import 'widgets/reminder_page.dart';
import 'widgets/features_page.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildProgressIndicator(),
            Expanded(
              child: Obx(() => _buildCurrentPage()),
            ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Obx(() {
      final ctx = Get.context!;
      final scheme = Theme.of(ctx).colorScheme;
      final track = scheme.outline.withValues(alpha: 0.45);
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingLg,
          vertical: AppDimens.spacingMd,
        ),
        child: Row(
          children: List.generate(controller.totalPages, (index) {
            final isActive = index == controller.currentPage.value;
            final isCompleted = index < controller.currentPage.value;
            
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index < controller.totalPages - 1 ? 8 : 0),
                decoration: BoxDecoration(
                  color: isActive
                      ? scheme.primary
                      : isCompleted
                          ? scheme.primary.withValues(alpha: 0.55)
                          : track,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
                  .animate(target: isActive ? 1 : 0)
                  .scaleX(begin: 0.8, end: 1, duration: 300.ms),
            );
          }),
        ),
      );
    });
  }

  Widget _buildCurrentPage() {
    switch (controller.currentPage.value) {
      case 0:
        return const WelcomePage();
      case 1:
        return const GoalsPage();
      case 2:
        return const HabitsPage();
      case 3:
        return const ReminderPage();
      case 4:
        return const FeaturesPage();
      default:
        return const WelcomePage();
    }
  }

  Widget _buildBottomButtons() {
    return Obx(() {
      final isLastPage = controller.currentPage.value == controller.totalPages - 1;
      final isFirstPage = controller.currentPage.value == 0;

      return Container(
        padding: EdgeInsets.only(
          left: AppDimens.spacingLg,
          right: AppDimens.spacingLg,
          bottom: MediaQuery.of(Get.context!).padding.bottom + AppDimens.spacingLg,
          top: AppDimens.spacingMd,
        ),
        decoration: BoxDecoration(
          color: Theme.of(Get.context!).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            if (!isFirstPage)
              Expanded(
                child: SecondaryButton(
                  text: 'Back',
                  onPressed: controller.previousPage,
                ),
              ),
            if (!isFirstPage) const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              flex: isFirstPage ? 1 : 1,
              child: Obx(() => PrimaryButton(
                text: isLastPage ? 'Get Started' : 'Next',
                isLoading: controller.isLoading.value,
                onPressed: isLastPage
                    ? controller.completeOnboarding
                    : (controller.canProceed() ? controller.nextPage : null),
              )),
            ),
          ],
        ),
      );
    });
  }
}
