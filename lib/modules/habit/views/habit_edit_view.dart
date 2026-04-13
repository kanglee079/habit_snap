import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../core/widgets/buttons.dart';
import '../controllers/habit_controller.dart';

class HabitEditView extends GetView<HabitController> {
  const HabitEditView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.isEditing ? 'Edit Habit' : 'New Habit')),
        actions: [
          if (controller.isEditing)
            IconButton(
              icon: const Icon(Icons.archive_outlined),
              onPressed: () => _showArchiveDialog(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreviewCard(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Habit Name'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildTitleInput(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Choose Icon'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildIconSelector(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Choose Color'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildColorSelector(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Reminder Time'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildReminderTime(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Repeat Days'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildDaySelector(context),
            const SizedBox(height: AppDimens.spacing2xl),
            _buildSectionTitle(context, 'Note (Optional)'),
            const SizedBox(height: AppDimens.spacingMd),
            _buildNoteInput(context),
            const SizedBox(height: AppDimens.spacing3xl),
            Obx(() => PrimaryButton(
              text: controller.isEditing ? 'Save Changes' : 'Create Habit',
              isLoading: controller.isLoading.value,
              onPressed: controller.isValid ? controller.saveHabit : null,
            )),
            const SizedBox(height: AppDimens.spacingXl),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard(BuildContext context) {
    return Obx(() => Container(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        color: Color(controller.colorValue.value).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        border: Border.all(
          color: Color(controller.colorValue.value).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Color(controller.colorValue.value).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Center(
              child: Text(
                controller.icon.value,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.title.value.isEmpty ? 'Habit Name' : controller.title.value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: controller.title.value.isEmpty
                        ? context.textLowEmphasis
                        : context.textHighEmphasis,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: context.textLowEmphasis,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      controller.reminderTime.value,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.textMediumEmphasis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: context.textMediumEmphasis,
      ),
    );
  }

  Widget _buildTitleInput(BuildContext context) {
    return TextField(
      onChanged: controller.setTitle,
      controller: TextEditingController(text: controller.title.value)
        ..selection = TextSelection.fromPosition(
          TextPosition(offset: controller.title.value.length),
        ),
      decoration: const InputDecoration(
        hintText: 'e.g., Drink water',
      ),
      textCapitalization: TextCapitalization.words,
    );
  }

  Widget _buildIconSelector(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: HabitController.availableIcons.length,
        itemBuilder: (context, index) {
          final icon = HabitController.availableIcons[index];
          return Obx(() {
            final isSelected = controller.icon.value == icon;
            return GestureDetector(
              onTap: () => controller.setIcon(icon),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 52,
                margin: const EdgeInsets.only(right: AppDimens.spacingSm),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Color(controller.colorValue.value).withValues(alpha: 0.2)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(
                    color: isSelected
                        ? Color(controller.colorValue.value)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(icon, style: const TextStyle(fontSize: 24)),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildColorSelector(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: HabitController.availableColors.length,
        itemBuilder: (context, index) {
          final color = HabitController.availableColors[index];
          return Obx(() {
            final isSelected = controller.colorValue.value == color;
            return GestureDetector(
              onTap: () => controller.setColor(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                margin: const EdgeInsets.only(right: AppDimens.spacingMd),
                decoration: BoxDecoration(
                  color: Color(color),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.transparent,
                    width: 3,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Color(color).withValues(alpha: 0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildReminderTime(BuildContext context) {
    return Obx(() => GestureDetector(
      onTap: controller.selectTime,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time, color: context.textMediumEmphasis),
            const SizedBox(width: AppDimens.spacingMd),
            Text(
              controller.reminderTime.value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: context.textHighEmphasis,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: context.textLowEmphasis),
          ],
        ),
      ),
    ));
  }

  Widget _buildDaySelector(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final day = index + 1;
        final isSelected = controller.repeatDays.contains(day);
        return GestureDetector(
          onTap: () => controller.toggleDay(day),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isSelected
                  ? Color(controller.colorValue.value)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Center(
              child: Text(
                days[index],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : context.textMediumEmphasis,
                ),
              ),
            ),
          ),
        );
      }),
    ));
  }

  Widget _buildNoteInput(BuildContext context) {
    return TextField(
      onChanged: controller.setNote,
      controller: TextEditingController(text: controller.note.value)
        ..selection = TextSelection.fromPosition(
          TextPosition(offset: controller.note.value.length),
        ),
      maxLines: 3,
      decoration: const InputDecoration(
        hintText: 'Add a note...',
      ),
    );
  }

  void _showArchiveDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Archive Habit'),
        content: const Text('Are you sure you want to archive this habit? You can restore it later from settings.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.archiveHabit();
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }
}
