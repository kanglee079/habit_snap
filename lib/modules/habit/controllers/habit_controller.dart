import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../controllers/app_controller.dart';
import '../../../data/models/models.dart';

class HabitController extends GetxController {
  final Rx<Habit?> editingHabit = Rx<Habit?>(null);
  final RxString title = ''.obs;
  final RxString icon = '💪'.obs;
  final RxInt colorValue = 0xFF6366F1.obs;
  final RxString reminderTime = '09:00'.obs;
  final RxList<int> repeatDays = <int>[1, 2, 3, 4, 5, 6, 7].obs;
  final RxString note = ''.obs;
  final RxBool isLoading = false.obs;

  AppController get appController => AppController.to;

  bool get isEditing => editingHabit.value != null;
  bool get isValid => title.value.trim().isNotEmpty;

  static const List<String> availableIcons = [
    '💪', '💧', '📚', '🧘', '🚶', '😴', '📖', '🧘‍♂️', '📵', '✍️',
    '🥗', '🎯', '⚡', '🔥', '🌟', '💯', '🏃', '🧠', '🎨', '💻',
    '🌱', '☀️', '🌙', '🎵', '📝', '🏋️', '🚴', '🏊', '⏰', '🛌',
  ];

  static const List<int> availableColors = [
    0xFF6366F1, 0xFF10B981, 0xFFF59E0B, 0xFFEF4444, 0xFF8B5CF6,
    0xFFEC4899, 0xFF14B8A6, 0xFFF97316, 0xFF06B6D4, 0xFF84CC16,
  ];

  @override
  void onInit() {
    super.onInit();
    _loadHabitData();
  }

  void _loadHabitData() {
    final habit = Get.arguments as Habit?;
    if (habit != null) {
      editingHabit.value = habit;
      title.value = habit.title;
      icon.value = habit.icon;
      colorValue.value = habit.colorValue;
      reminderTime.value = habit.reminderTime ?? '09:00';
      repeatDays.value = List.from(habit.repeatDays);
      note.value = habit.note ?? '';
    }
  }

  void setTitle(String value) {
    title.value = value;
  }

  void setIcon(String value) {
    icon.value = value;
  }

  void setColor(int value) {
    colorValue.value = value;
  }

  void setReminderTime(String value) {
    reminderTime.value = value;
  }

  void toggleDay(int day) {
    if (repeatDays.contains(day)) {
      if (repeatDays.length > 1) {
        repeatDays.remove(day);
      }
    } else {
      repeatDays.add(day);
    }
  }

  void setNote(String value) {
    note.value = value;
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

  Future<void> saveHabit() async {
    if (!isValid || isLoading.value) return;
    isLoading.value = true;

    try {
      if (isEditing) {
        final updated = editingHabit.value!.copyWith(
          title: title.value.trim(),
          icon: icon.value,
          colorValue: colorValue.value,
          reminderTime: reminderTime.value,
          repeatDays: repeatDays.toList(),
          note: note.value.isNotEmpty ? note.value : null,
        );
        await appController.updateHabit(updated);
      } else {
        if (!appController.canAddMoreHabits) {
          Get.snackbar(
            'Limit reached',
            'Free plan allows up to 3 habits. Upgrade to add more.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          return;
        }

        final habit = Habit(
          id: const Uuid().v4(),
          title: title.value.trim(),
          icon: icon.value,
          colorValue: colorValue.value,
          reminderTime: reminderTime.value,
          repeatDays: repeatDays.toList(),
          note: note.value.isNotEmpty ? note.value : null,
          createdAt: DateTime.now(),
        );
        await appController.addHabit(habit);
      }

      Get.back();
      Get.snackbar(
        'Saved',
        isEditing ? 'Habit updated' : 'Habit created',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> archiveHabit() async {
    if (!isEditing) return;

    await appController.archiveHabit(editingHabit.value!.id);
    Get.back();
    Get.snackbar(
      'Archived',
      'Habit moved to archive',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
