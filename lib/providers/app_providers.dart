import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../features/emergency_cases/providers/emergency_cases_provider.dart';
import '../features/medical_reports/providers/medical_reports_provider.dart';
import '../features/messaging/providers/messaging_provider.dart';
import '../features/messaging/providers/user_provider.dart';
import '../services/connectivity_service.dart';
import '../services/notification_service.dart';
import '../services/sync_service.dart';

class AppProviders {
  static List<SingleChildWidget> providers = [
    // Services
    ChangeNotifierProvider<ConnectivityService>(
      create: (_) => ConnectivityService(),
    ),
    ChangeNotifierProvider<NotificationService>(
      create: (_) => NotificationService(),
    ),
    ChangeNotifierProvider<SyncService>(
      create: (_) => SyncService(),
    ),

    // Feature Providers
    ChangeNotifierProvider<UserProvider>(
      create: (_) => UserProvider(),
    ),
    ChangeNotifierProvider<EmergencyCasesProvider>(
      create: (_) => EmergencyCasesProvider(),
    ),
    ChangeNotifierProvider<MedicalReportsProvider>(
      create: (_) => MedicalReportsProvider(),
    ),
    ChangeNotifierProvider<MessagingProvider>(
      create: (_) => MessagingProvider(),
    ),
  ];
}
