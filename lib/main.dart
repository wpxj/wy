import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase_client.dart';
import 'controllers/user_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/weight_controller.dart';
import 'controllers/weather_controller.dart';
import 'services/settings_service.dart';
import 'services/health_sync_service.dart';
import 'theme/app_theme.dart';
import 'views/auth/login_page.dart';
import 'views/home/home_page.dart';
import 'views/health/steps_page.dart';
import 'views/health/water_page.dart';
import 'views/health/sleep_page.dart';
import 'views/health/heart_rate_page.dart';
import 'views/health/weight_page.dart';
import 'views/profile/profile_page.dart';
import 'views/profile/profile_setup_page.dart';
import 'views/settings/notification_settings_page.dart';
import 'views/settings/privacy_settings_page.dart';
import 'views/weather/weather_page.dart';
import 'views/report/report_preview_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.instance.initialize();

  await SettingsService.instance.init();

  Get.put(UserController());
  Get.put(HealthController());
  Get.put(WeightController());
  Get.put(WeatherController());

  SupabaseService.instance.client.auth.onAuthStateChange.listen((event) {
    if (event.event == AuthChangeEvent.signedIn) {
      _syncTodayHealthData();
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '黄精健康',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightExpressiveTheme,
      darkTheme: AppTheme.darkExpressiveTheme,
      themeMode: ThemeMode.system,
      home: const LoginPage(),
      getPages: [
        GetPage(name: '/login', page: () => const LoginPage()),
        GetPage(name: '/home', page: () => const HomePage()),
        GetPage(name: '/steps', page: () => const StepsPage()),
        GetPage(name: '/water', page: () => const WaterPage()),
        GetPage(name: '/sleep', page: () => const SleepPage()),
        GetPage(name: '/heart', page: () => const HeartRatePage()),
        GetPage(name: '/weight', page: () => const WeightPage()),
        GetPage(name: '/profile', page: () => const ProfilePage()),
        GetPage(name: '/profile-setup', page: () => const ProfileSetupPage()),
        GetPage(name: '/notification-settings', page: () => const NotificationSettingsPage()),
        GetPage(name: '/privacy-settings', page: () => const PrivacySettingsPage()),
        GetPage(name: '/weather', page: () => const WeatherPage()),
        GetPage(name: '/report-preview', page: () => ReportPreviewPage(type: 'daily')),
      ],
    );
  }
}

Future<void> _syncTodayHealthData() async {
  await Future.delayed(const Duration(seconds: 5));
  try {
    final hasRecord = await HealthSyncService.instance.hasTodayRecord();
    if (!hasRecord) {
      await HealthSyncService.instance.smartSync();
    }
  } catch (e) {
    debugPrint('[main] health sync error: $e');
  }
}