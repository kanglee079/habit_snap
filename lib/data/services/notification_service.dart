import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/habit.dart';

/// Phạm vi ID thông báo:
///   0             – daily global reminder (cũ)
///   1000–1999     – re-reminder (cũ)
///   2000+         – habit cá nhân, mỗi habit 1 ID = hash(habit.id) % 10000 + 2000
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _habitIdBase = 2000;
  static const String _habitChannelId = 'habit_reminder';
  static const String _habitChannelName = 'Habit Reminders';
  static const String _habitChannelDesc = 'Individual reminders for each habit';

  // ---- init ----------------------------------------------------------------
  static Future<void> init() async {
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }

  static void _onNotificationTap(NotificationResponse response) {
    // TODO: navigate to specific habit detail if needed
  }

  // ---- permission -----------------------------------------------------------
  static Future<bool> requestPermission() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }

    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return false;
  }

  // ---- schedule per habit ---------------------------------------------------
  /// Tính stable notification ID từ habit.id
  static int habitNotificationId(String habitId) {
    return habitId.hashCode.abs() % 10000 + _habitIdBase;
  }

  /// Đăng ký hoặc cập nhật thông báo cho 1 habit.
  /// Gọi khi: tạo habit, sửa reminderTime, bật/tắt notification trong settings.
  static Future<void> scheduleHabitReminder(Habit habit) async {
    // Không có giờ nhắc → xóa thông báo cũ nếu có
    final raw = habit.reminderTime?.trim();
    if (raw == null || raw.isEmpty) {
      await cancelHabitReminder(habit.id);
      return;
    }

    final parts = raw.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    // Chỉ gửi nếu hôm nay nằm trong repeatDays
    final today = DateTime.now().weekday; // 1=Mon … 7=Sun
    if (!habit.repeatDays.contains(today)) return;

    await _notifications.zonedSchedule(
      habitNotificationId(habit.id),
      '⏰ ${habit.title}',
      'Time for your habit!',
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _habitChannelId,
          _habitChannelName,
          channelDescription: _habitChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(
            'Time for habit "${habit.title}"!',
            htmlFormatBigText: true,
          ),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Hủy thông báo của 1 habit (khi xóa habit hoặc xóa reminderTime).
  static Future<void> cancelHabitReminder(String habitId) async {
    await _notifications.cancel(habitNotificationId(habitId));
  }

  /// Đồng bộ lại toàn bộ thông báo habit.
  /// Gọi khi: app khởi động, hoặc khi có thay đổi lớn.
  static Future<void> syncAllHabitReminders(List<Habit> habits) async {
    await cancelAllHabitReminders();
    for (final habit in habits) {
      await scheduleHabitReminder(habit);
    }
  }

  static Future<void> cancelAllHabitReminders() async {
    final pending = await _notifications.pendingNotificationRequests();
    for (final p in pending) {
      if (p.id >= _habitIdBase) {
        await _notifications.cancel(p.id);
      }
    }
  }

  // ---- daily global reminder (cũ, vẫn giữ) --------------------------------
  static Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminder',
          channelDescription: 'Daily habit reminder',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ---- re-reminder (cũ) ----------------------------------------------------
  static Future<void> scheduleReReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _notifications.zonedSchedule(
      id + 1000,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          're_reminder',
          'Follow-up Reminder',
          channelDescription: 'Reminder for incomplete habits',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ---- helpers --------------------------------------------------------------
  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'instant',
          'Instant Notification',
          channelDescription: 'Instant notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}
