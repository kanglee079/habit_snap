import 'package:get/get.dart';
import '../../stats/controllers/stats_controller.dart';
import '../../calendar/controllers/calendar_controller.dart';
import '../../settings/controllers/settings_controller.dart';

/// Registers all shell controllers so they are available as soon as the app starts.
/// Using `permanent: true` so they survive tab switches and navigation.
class SharedBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(StatsController(), permanent: true);
    Get.put(CalendarController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
  }
}
