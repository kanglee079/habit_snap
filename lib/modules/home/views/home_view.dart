import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../../../controllers/app_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/habit_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/models.dart';
import '../../../data/services/habit_score_service.dart';
import '../controllers/home_controller.dart';
import 'widgets/home_header.dart';
import 'widgets/xp_popup.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final ConfettiController _confettiController;
  Worker? _confettiWorker;
  HomeController get _home => Get.find<HomeController>();
  AppController get _app => AppController.to;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _confettiWorker = ever<int>(_app.confettiTick, (_) {
      if (!mounted) return;
      _confettiController.play();
    });
  }

  @override
  void dispose() {
    _confettiWorker?.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.primary;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async => _home.refreshData(),
              color: primary,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Obx(() => HomeHeader(
                      greeting: _home.getGreeting(),
                      dateString: _home.getDateString(),
                      completedCount: _home.getTodayCompleted(),
                      totalCount: _home.getTodayTotal(),
                      progress: _home.getProgress(),
                    )),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.spacingLg,
                        AppDimens.spacingXl,
                        AppDimens.spacingLg,
                        AppDimens.spacingMd,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Habits",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Obx(() {
                            final habits = _home.appController.habits;
                            if (habits.length < 3 &&
                                !_home.appController.isPremium.value) {
                              return GestureDetector(
                                onTap: () => Get.toNamed('/habit/edit'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimens.spacingMd,
                                    vertical: AppDimens.spacingSm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.12),
                                    borderRadius:
                                        BorderRadius.circular(AppDimens.radiusFull),
                                    border: Border.all(
                                      color: primary.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add, size: 16, color: primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Add',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                        ],
                      ),
                    ),
                  ),
                  Obx(() {
                    final habits = _home.appController.habits;
                    if (habits.isEmpty) {
                      return SliverToBoxAdapter(
                        child: EmptyState(
                          title: 'No habits yet',
                          subtitle: 'Add your first habit to start tracking',
                          icon: Icons.check_circle_outline,
                          buttonText: 'Add Habit',
                          onButtonPressed: () => Get.toNamed('/habit/edit'),
                        ),
                      );
                    }
                    return _buildHabitSliverList(habits);
                  }),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 100),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.vintageGold,
                AppColors.accentLight,
                AppColors.surface,
                AppColors.primaryLight,
                AppColors.secondaryLight,
              ],
              numberOfParticles: 28,
              emissionFrequency: 0.05,
              maxBlastForce: 18,
              minBlastForce: 8,
            ),
          ),
          const XpPopup(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(
            color: scheme.outline.withValues(alpha: 0.35),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.spacingLg,
            vertical: AppDimens.spacingSm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context: context,
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: true,
                onTap: () {},
              ),
              _buildNavItem(
                context: context,
                icon: Icons.bar_chart_rounded,
                label: 'Stats',
                isSelected: false,
                onTap: () => Get.toNamed('/stats'),
              ),
              _buildNavItem(
                context: context,
                icon: Icons.calendar_today_rounded,
                label: 'Calendar',
                isSelected: false,
                onTap: () => Get.toNamed('/calendar'),
              ),
              _buildNavItem(
                context: context,
                icon: Icons.settings_rounded,
                label: 'Settings',
                isSelected: false,
                onTap: () => Get.toNamed('/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final active = scheme.primary;
    final muted = scheme.onSurface.withValues(alpha: 0.45);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingMd,
          vertical: AppDimens.spacingSm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? active : muted,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? active : muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(
      BuildContext context, String habitTitle) async {
    return await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "$habitTitle"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
        false;
  }

  Widget _buildHabitSliverList(RxList<Habit> habits) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingLg),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final habit = habits[index];
            final status = _home.appController.getHabitStatus(habit.id);
            final streak = _home.appController.getStreak(habit.id);

            return Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.spacingMd),
              child: Dismissible(
                key: Key(habit.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppDimens.radiusXl),
                  ),
                  child: const Icon(Icons.delete_outline, color: AppColors.error),
                ),
                confirmDismiss: (direction) async {
                  return await _showDeleteConfirmation(context, habit.title);
                },
                onDismissed: (direction) {
                  _home.appController.deleteHabit(habit.id);
                },
                child: HabitCard(
                  title: habit.title,
                  icon: habit.icon,
                  color: Color(habit.colorValue),
                  reminderTime: habit.reminderTime,
                  status: status,
                  streak: streak,
                  score: HabitScoreService.getScore(habit.id),
                  onComplete: status == HabitLog.statusPending || status == HabitLog.statusSkipped
                      ? () => _home.completeHabit(habit.id)
                      : null,
                  onSkip: status == HabitLog.statusPending
                      ? () => _home.skipHabit(habit.id)
                      : null,
                  onTap: () => Get.toNamed('/habit/edit', arguments: habit),
                ),
              ),
            );
          },
          childCount: habits.length,
        ),
      ),
    );
  }
}
