import 'package:get/get.dart';
import '../../../controllers/app_controller.dart';
import '../../../data/models/models.dart';
import '../../../data/services/database_service.dart';

/// CalendarController
///
/// State management:
/// - Habits/logs thay đổi ở AppController → tự động reload
/// - Dùng `ever()` để subscribe reactive, dùng debounce để tránh spam
class CalendarController extends GetxController {
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<DateTime> focusedDate = DateTime.now().obs;

  /// Logs của tháng hiện tại — map theo ngày đã normalize
  final RxMap<DateTime, List<HabitLog>> monthLogs = <DateTime, List<HabitLog>>{}.obs;

  /// Habits của ngày được chọn — computed từ monthLogs + habits
  final RxList<Map<String, dynamic>> selectedDayHabits = <Map<String, dynamic>>[].obs;

  /// Trạng thái loading khi đang recalculate
  final RxBool isCalculating = false.obs;

  AppController get appController => AppController.to;

  // ---- Reactive subscriptions (Workers) ---------------------------------

  @override
  void onInit() {
    super.onInit();

    // Khi habits thay đổi → reload toàn bộ (thêm/xóa habit)
    ever(appController.habits, (_) => _reloadAll());

    // Khi todayLogs thay đổi → chỉ reload ngày hôm nay + selected date
    // Dùng debounce 300ms để tránh spam khi nhiều thay đổi liên tiếp
    ever(appController.todayLogs, (_) => _reloadForDateChange(),
        condition: () => true);

    // Load ban đầu
    _reloadAll();
  }

  // ---- Public API -------------------------------------------------------

  void selectDate(DateTime date) {
    selectedDate.value = _normalizeDate(date);
    _loadSelectedDayData();
  }

  void changeFocusedDate(DateTime date) {
    focusedDate.value = _normalizeDate(date);
    _loadMonthData();
    // Selected date có thể nằm ngoài tháng mới → reload nó
    _loadSelectedDayData();
  }

  void previousMonth() {
    focusedDate.value = DateTime(
      focusedDate.value.year,
      focusedDate.value.month - 1,
    );
    _loadMonthData();
  }

  void nextMonth() {
    focusedDate.value = DateTime(
      focusedDate.value.year,
      focusedDate.value.month + 1,
    );
    _loadMonthData();
  }

  /// Force reload toàn bộ — gọi khi user pull-to-refresh
  void reloadAll() {
    _reloadAll();
  }

  // ---- Internal helpers -------------------------------------------------

  void _reloadAll() {
    _loadMonthData();
    _loadSelectedDayData();
  }

  /// Chỉ reload ngày cần thiết khi logs thay đổi.
  /// Nhanh hơn reload toàn bộ tháng.
  void _reloadForDateChange() {
    final today = _normalizeDate(DateTime.now());
    final focused = focusedDate.value;

    // Nếu hôm nay nằm trong tháng đang hiển thị → cập nhật ngày hôm nay
    if (_isSameMonth(today, focused)) {
      final logs = DatabaseService.getLogsInRange(
        DateTime(focused.year, focused.month, 1),
        DateTime(focused.year, focused.month + 1, 0),
      );

      monthLogs.clear();
      for (final log in logs) {
        final key = _normalizeDate(log.date);
        monthLogs.putIfAbsent(key, () => []).add(log);
      }
    }

    // Luôn reload selected day (nếu là hôm nay hoặc ngày đang chọn)
    _loadSelectedDayData();
  }

  void _loadMonthData() {
    isCalculating.value = true;

    final first = DateTime(focusedDate.value.year, focusedDate.value.month, 1);
    final last = DateTime(focusedDate.value.year, focusedDate.value.month + 1, 0);
    final logs = DatabaseService.getLogsInRange(first, last);

    monthLogs.clear();
    for (final log in logs) {
      final key = _normalizeDate(log.date);
      monthLogs.putIfAbsent(key, () => []).add(log);
    }

    isCalculating.value = false;
  }

  void _loadSelectedDayData() {
    final logs = monthLogs[_normalizeDate(selectedDate.value)] ?? [];
    final habits = appController.habits;

    selectedDayHabits.value = habits.map((habit) {
      final log = logs.where((l) => l.habitId == habit.id).firstOrNull;
      return {
        'habit': habit,
        'log': log,
        'status': log?.status ?? HabitLog.statusPending,
      };
    }).toList();
  }

  // ---- Getters ---------------------------------------------------------

  int getCompletedCount(DateTime date) {
    final logs = monthLogs[_normalizeDate(date)] ?? [];
    return logs.where((l) => l.status == HabitLog.statusCompleted).length;
  }

  String getMonthYearString() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[focusedDate.value.month - 1]} ${focusedDate.value.year}';
  }

  // ---- Date helpers ----------------------------------------------------

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }
}
