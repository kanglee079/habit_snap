import 'package:get/get.dart';
import '../controllers/stats_controller.dart';

class StatsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(StatsController(), permanent: true);
  }
}
