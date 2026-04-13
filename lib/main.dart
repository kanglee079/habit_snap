import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/keyboard_utils.dart';
import 'routes/app_routes.dart';
import 'controllers/app_controller.dart';
import 'modules/home/controllers/home_controller.dart';
import 'modules/shared/bindings/shared_bindings.dart';
import 'data/services/database_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/iap_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Disable google_fonts runtime fetching — fonts will use system defaults.
  // This prevents SSL/network errors on devices with incorrect clock settings.
  GoogleFonts.config.allowRuntimeFetching = false;

  await Hive.initFlutter();
  await DatabaseService.init();
  await NotificationService.init();
  await IAPService.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(const HabitSnapApp());
}

class HabitSnapApp extends StatelessWidget {
  const HabitSnapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DismissKeyboard(
      child: GetMaterialApp(
        title: 'HabitSnap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: ThemeMode.system,
        initialBinding: AppBindings(),
        initialRoute: AppRoutes.onboarding,
        getPages: AppPages.pages,
      ),
    );
  }
}

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(AppController(), permanent: true);
    SharedBindings().dependencies();
    Get.put(HomeController(), permanent: true);
  }
}
