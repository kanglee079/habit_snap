import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../../../controllers/app_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/habit_sort.dart';
import '../../../core/widgets/habit_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/views/widgets/home_header.dart';
import '../../home/views/widgets/motivation_banner.dart';
import '../../stats/views/stats_view.dart';
import '../../calendar/views/calendar_view.dart';
import '../../settings/views/settings_view.dart';
import '../../moments/controllers/moments_controller.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final ConfettiController _confettiController;
  Worker? _confettiWorker;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _confettiWorker = ever<int>(AppController.to.confettiTick, (_) {
      if (!mounted) return;
      _confettiController.play();
    });
    // 注册 MomentsController
    if (!Get.isRegistered<MomentsController>()) {
      Get.put(MomentsController());
    }
  }

  @override
  void dispose() {
    _confettiWorker?.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeCtrl = Get.find<HomeController>();
    final appCtrl = AppController.to;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async => homeCtrl.refreshData(),
              color: scheme.primary,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Obx(() => HomeHeader(
                      greeting: homeCtrl.getGreeting(),
                      dateString: homeCtrl.getDateString(),
                      completedCount: homeCtrl.getTodayCompleted(),
                      totalCount: homeCtrl.getTodayTotal(),
                      progress: homeCtrl.getProgress(),
                    )),
                  ),
                  const SliverToBoxAdapter(child: MotivationBanner()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.spacingLg, AppDimens.spacingXl,
                        AppDimens.spacingLg, AppDimens.spacingMd,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Today's Habits",
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ordered by reminder time',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurface.withValues(alpha: 0.55),
                                    ),
                              ),
                            ],
                          ),
                          Obx(() {
                            if (appCtrl.habits.length < 3 && !appCtrl.isPremium.value) {
                              return GestureDetector(
                                onTap: () => Get.toNamed('/habit/edit'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimens.spacingMd,
                                    vertical: AppDimens.spacingSm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                                    border: Border.all(
                                      color: scheme.primary.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add, size: 16, color: scheme.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Add',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: scheme.primary,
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
                    final habits = sortHabitsByReminderTime(appCtrl.habits);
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
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingLg),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final habit = habits[index];
                            final status = appCtrl.getHabitStatus(habit.id);
                            final streak = appCtrl.getStreak(habit.id);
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
                                confirmDismiss: (_) => _showDeleteConfirmation(context, habit.title),
                                onDismissed: (_) => appCtrl.deleteHabit(habit.id),
                                child: HabitCard(
                                  title: habit.title,
                                  icon: habit.icon,
                                  color: Color(habit.colorValue),
                                  reminderTime: habit.reminderTime,
                                  status: status,
                                  streak: streak,
                                  onComplete: status == 'pending' || status == 'skipped'
                                      ? () => homeCtrl.completeHabit(habit.id)
                                      : null,
                                  onSkip: status == 'pending'
                                      ? () => homeCtrl.skipHabit(habit.id)
                                      : null,
                                  onUndo: (status == 'completed' || status == 'skipped')
                                      ? () => homeCtrl.undoAction(habit.id)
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
                  }),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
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
        ],
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context, String habitTitle) async {
    return await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "$habitTitle"?'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeTab(),
    const StatsView(),
    const CalendarView(),
    const SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(context),
      // 时刻画廊 FAB - 居中显示在底部导航栏上方
      floatingActionButton: GetBuilder<HomeController>(
        builder: (ctrl) {
          // 确保 MomentsController 已注册
          if (!Get.isRegistered<MomentsController>()) {
            Get.put(MomentsController());
          }
          final momentsCtrl = ctrl.momentsCtrl;
          final count = momentsCtrl.todayCount;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: () => ctrl.goToMoments(),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 26),
                ),
              ),
              // 今日时刻数量徽章
              if (count > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B6B),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count > 9 ? '9+' : count.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      )
          .animate()
          .fadeIn(delay: const Duration(milliseconds: 600), duration: const Duration(milliseconds: 400))
          .scale(begin: const Offset(0, 0), end: const Offset(1, 1)),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.primary;
    final muted = scheme.onSurface.withValues(alpha: 0.45);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline.withValues(alpha: 0.3))),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingMd, vertical: AppDimens.spacingXs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context, Icons.home_rounded, 'Home', 0, primary, muted),
              _buildNavItem(context, Icons.bar_chart_rounded, 'Stats', 1, primary, muted),
              _buildNavItem(context, Icons.calendar_today_rounded, 'Calendar', 2, primary, muted),
              _buildNavItem(context, Icons.settings_rounded, 'Settings', 3, primary, muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    int index,
    Color active,
    Color muted,
  ) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingMd, vertical: AppDimens.spacingSm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? active : muted, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? active : muted),
            ),
          ],
        ),
      ),
    );
  }
}
