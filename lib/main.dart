import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/database/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'features/emergency_cases/models/emergency_case.dart';
import 'features/medical_reports/models/medical_report.dart';
import 'features/messaging/models/message.dart';
import 'features/messaging/models/user.dart';
import 'providers/app_providers.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(EmergencyCaseAdapter());
  Hive.registerAdapter(EmergencyTypeAdapter());
  Hive.registerAdapter(MedicalReportAdapter());
  Hive.registerAdapter(MessageAdapter());
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(UserRoleAdapter());

  // Initialize Hive boxes
  await HiveService.initialize();

  runApp(const EmergencyCareApp());
}

class EmergencyCareApp extends StatelessWidget {
  const EmergencyCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.providers,
      child: MaterialApp(
        title: 'Emergency Care App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
