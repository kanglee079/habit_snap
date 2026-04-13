import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../controllers/app_controller.dart';
import '../../../data/models/models.dart';
import '../../../data/services/notification_service.dart';

class OnboardingController extends GetxController {
  final int totalPages = 5;
  final RxInt currentPage = 0.obs;
  final RxList<String> selectedGoals = <String>[].obs;
  final RxList<String> selectedHabitIds = <String>[].obs;
  final RxString reminderTime = '09:00'.obs;
  final RxBool isLoading = false.obs;

  /// Predefined habit templates.
  static final List<Map<String, dynamic>> _allTemplates = [
    {'id': 'drink_water', 'title': 'Drink Water', 'icon': '💧', 'colorValue': 0xFF06B6D4, 'isPremium': false},
    {'id': 'read_10min', 'title': 'Read 10 Minutes', 'icon': '📚', 'colorValue': 0xFF6366F1, 'isPremium': false},
    {'id': 'stretch_5min', 'title': 'Stretch 5 Minutes', 'icon': '🧘', 'colorValue': 0xFF10B981, 'isPremium': false},
    {'id': 'walk_15min', 'title': 'Walk 15 Minutes', 'icon': '🚶', 'colorValue': 0xFF84CC16, 'isPremium': false},
    {'id': 'sleep_before_11', 'title': 'Sleep Before 11 PM', 'icon': '😴', 'colorValue': 0xFF8B5CF6, 'isPremium': false},
    {'id': 'study_10min', 'title': 'Study 10 Minutes', 'icon': '📖', 'colorValue': 0xFFF59E0B, 'isPremium': false},
    {'id': 'meditate_5min', 'title': 'Meditate 5 Minutes', 'icon': '🧘', 'colorValue': 0xFFEC4899, 'isPremium': false},
    {'id': 'no_social', 'title': 'Reduce Social Media', 'icon': '📵', 'colorValue': 0xFFEF4444, 'isPremium': false},
    {'id': 'journal', 'title': 'Write Journal', 'icon': '✍️', 'colorValue': 0xFFF97316, 'isPremium': false},
    {'id': 'no_snacks', 'title': 'No Snacking', 'icon': '🥗', 'colorValue': 0xFF14B8A6, 'isPremium': false},
  ];

  static final Map<String, List<String>> _habitGoals = {
    'drink_water': ['Health'],
    'read_10min': ['Focus', 'Productivity'],
    'stretch_5min': ['Health'],
    'walk_15min': ['Health'],
    'sleep_before_11': ['Health', 'Focus'],
    'study_10min': ['Focus', 'Productivity'],
    'meditate_5min': ['Mindfulness'],
    'no_social': ['Focus', 'Mindfulness'],
    'journal': ['Mindfulness', 'Productivity'],
    'no_snacks': ['Health'],
  };

  /// Computed suggested habits based on selected goals.
  /// Uses `.obs` so Obx can react to it properly.
  List<Map<String, dynamic>> get suggestedHabits {
    if (selectedGoals.isEmpty) return _allTemplates;
    return _allTemplates.where((habit) {
      final goals = _habitGoals[habit['id']] ?? [];
      return goals.any((g) => selectedGoals.contains(g));
    }).toList();
  }

  AppController get appController => AppController.to;

  void nextPage() {
    if (currentPage.value < totalPages - 1) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      currentPage.value--;
    }
  }

  void toggleGoal(String goalId) {
    if (selectedGoals.contains(goalId)) {
      selectedGoals.remove(goalId);
    } else {
      selectedGoals.add(goalId);
    }
  }

  void toggleHabit(String habitId) {
    if (selectedHabitIds.contains(habitId)) {
      selectedHabitIds.remove(habitId);
    } else {
      if (selectedHabitIds.length < 3) {
        selectedHabitIds.add(habitId);
      }
    }
  }

  bool isHabitSelected(String habitId) {
    return selectedHabitIds.contains(habitId);
  }

  /// Add a fully custom habit created by the user.
  /// Returns the generated habit ID, or null if limit reached.
  String? addCustomHabit({
    required String name,
    required String icon,
    required int colorValue,
  }) {
    if (selectedHabitIds.length >= 3) return null;

    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    selectedHabitIds.add(id);

    _customHabits.add({
      'id': id,
      'title': name,
      'icon': icon,
      'colorValue': colorValue,
    });

    return id;
  }

  final List<Map<String, dynamic>> _customHabits = [];

  bool canProceed() {
    switch (currentPage.value) {
      case 0:
        return true;
      case 1:
        return selectedGoals.isNotEmpty;
      case 2:
        return selectedHabitIds.length == 3;
      case 3:
        return true;
      case 4:
        return true;
      default:
        return false;
    }
  }

  Future<void> completeOnboarding() async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final uuid = const Uuid();

      // Create habits from predefined templates
      for (final habitId in selectedHabitIds) {
        if (habitId.startsWith('custom_')) {
          // Custom habit — get from stored data
          Map<String, dynamic>? custom;
          try {
            custom = _customHabits.firstWhere((c) => c['id'] == habitId);
          } catch (_) {
            continue;
          }
          if (custom.isNotEmpty) {
            final habit = Habit(
              id: uuid.v4(),
              title: custom['title'] as String,
              icon: custom['icon'] as String,
              colorValue: custom['colorValue'] as int,
              reminderTime: reminderTime.value,
              repeatDays: [1, 2, 3, 4, 5, 6, 7],
              createdAt: DateTime.now(),
            );
            await appController.addHabit(habit);
          }
        } else {
          // Predefined template habit
          final template = _getTemplateById(habitId);
          if (template != null) {
            final habit = Habit(
              id: uuid.v4(),
              title: template['title'] as String,
              icon: template['icon'] as String,
              colorValue: template['colorValue'] as int,
              reminderTime: reminderTime.value,
              repeatDays: [1, 2, 3, 4, 5, 6, 7],
              createdAt: DateTime.now(),
              isPremium: template['isPremium'] as bool? ?? false,
            );
            await appController.addHabit(habit);
          }
        }
      }

      await appController.updateSettings(
        appController.settings.value.copyWith(
          hasCompletedOnboarding: true,
          selectedGoals: selectedGoals.toList(),
          dailyReminderTime: reminderTime.value,
        ),
      );

      await _scheduleReminder();

      Get.offAllNamed('/home');
    } catch (e) {
      Get.snackbar('Error', 'Failed to complete setup');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _scheduleReminder() async {
    final parts = reminderTime.value.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = int.tryParse(parts[1]) ?? 0;

    await NotificationService.scheduleDailyReminder(
      id: 1,
      title: 'HabitSnap',
      body: "Don't forget your habits today!",
      hour: hour,
      minute: minute,
    );
  }

  Map<String, dynamic>? _getTemplateById(String id) {
    final templates = [
      {'id': 'drink_water', 'title': 'Drink Water', 'icon': '💧', 'colorValue': 0xFF06B6D4, 'isPremium': false},
      {'id': 'read_10min', 'title': 'Read 10 Minutes', 'icon': '📚', 'colorValue': 0xFF6366F1, 'isPremium': false},
      {'id': 'stretch_5min', 'title': 'Stretch 5 Minutes', 'icon': '🧘', 'colorValue': 0xFF10B981, 'isPremium': false},
      {'id': 'walk_15min', 'title': 'Walk 15 Minutes', 'icon': '🚶', 'colorValue': 0xFF84CC16, 'isPremium': false},
      {'id': 'sleep_before_11', 'title': 'Sleep Before 11 PM', 'icon': '😴', 'colorValue': 0xFF8B5CF6, 'isPremium': false},
      {'id': 'study_10min', 'title': 'Study 10 Minutes', 'icon': '📖', 'colorValue': 0xFFF59E0B, 'isPremium': false},
      {'id': 'meditate_5min', 'title': 'Meditate 5 Minutes', 'icon': '🧘‍♂️', 'colorValue': 0xFFEC4899, 'isPremium': false},
      {'id': 'no_social', 'title': 'Reduce Social Media', 'icon': '📵', 'colorValue': 0xFFEF4444, 'isPremium': false},
      {'id': 'journal', 'title': 'Write Journal', 'icon': '✍️', 'colorValue': 0xFFF97316, 'isPremium': false},
      {'id': 'no_snacks', 'title': 'No Snacking', 'icon': '🥗', 'colorValue': 0xFF14B8A6, 'isPremium': false},
    ];

    for (final t in templates) {
      if (t['id'] == id) return t;
    }
    return null;
  }

  List<Map<String, dynamic>> getSuggestedHabits() {
    final all = [
      {'id': 'drink_water', 'title': 'Drink Water', 'icon': '💧', 'colorValue': 0xFF06B6D4, 'isPremium': false},
      {'id': 'read_10min', 'title': 'Read 10 Minutes', 'icon': '📚', 'colorValue': 0xFF6366F1, 'isPremium': false},
      {'id': 'stretch_5min', 'title': 'Stretch 5 Minutes', 'icon': '🧘', 'colorValue': 0xFF10B981, 'isPremium': false},
      {'id': 'walk_15min', 'title': 'Walk 15 Minutes', 'icon': '🚶', 'colorValue': 0xFF84CC16, 'isPremium': false},
      {'id': 'sleep_before_11', 'title': 'Sleep Before 11 PM', 'icon': '😴', 'colorValue': 0xFF8B5CF6, 'isPremium': false},
      {'id': 'study_10min', 'title': 'Study 10 Minutes', 'icon': '📖', 'colorValue': 0xFFF59E0B, 'isPremium': false},
      {'id': 'meditate_5min', 'title': 'Meditate 5 Minutes', 'icon': '🧘‍♂️', 'colorValue': 0xFFEC4899, 'isPremium': false},
      {'id': 'no_social', 'title': 'Reduce Social Media', 'icon': '📵', 'colorValue': 0xFFEF4444, 'isPremium': false},
      {'id': 'journal', 'title': 'Write Journal', 'icon': '✍️', 'colorValue': 0xFFF97316, 'isPremium': false},
      {'id': 'no_snacks', 'title': 'No Snacking', 'icon': '🥗', 'colorValue': 0xFF14B8A6, 'isPremium': false},
    ];

    if (selectedGoals.isEmpty) return all;

    return all.where((habit) {
      final goals = _getGoalsForHabit(habit['id'] as String);
      return goals.any((g) => selectedGoals.contains(g));
    }).toList();
  }

  List<String> _getGoalsForHabit(String habitId) {
    final mapping = {
      'drink_water': ['Health'],
      'read_10min': ['Focus', 'Productivity'],
      'stretch_5min': ['Health'],
      'walk_15min': ['Health'],
      'sleep_before_11': ['Health', 'Focus'],
      'study_10min': ['Focus', 'Productivity'],
      'meditate_5min': ['Mindfulness'],
      'no_social': ['Focus', 'Mindfulness'],
      'journal': ['Mindfulness', 'Productivity'],
      'no_snacks': ['Health'],
    };
    return mapping[habitId] ?? [];
  }

  Future<void> selectTime() async {
    final parts = reminderTime.value.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );

    final picked = await showTimePicker(
      context: Get.context!,
      initialTime: initialTime,
    );

    if (picked != null) {
      reminderTime.value =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    }
  }
}
