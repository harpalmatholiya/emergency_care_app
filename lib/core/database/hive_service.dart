import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class HiveService {
  static Future<void> initialize() async {
    await Hive.openBox(AppConstants.emergencyCasesBox);
    await Hive.openBox(AppConstants.medicalReportsBox);
    await Hive.openBox(AppConstants.messagesBox);
    await Hive.openBox(AppConstants.usersBox);
  }

  static Box get emergencyCasesBox => Hive.box(AppConstants.emergencyCasesBox);
  static Box get medicalReportsBox => Hive.box(AppConstants.medicalReportsBox);
  static Box get messagesBox => Hive.box(AppConstants.messagesBox);
  static Box get usersBox => Hive.box(AppConstants.usersBox);

  static Future<void> clearAllData() async {
    await emergencyCasesBox.clear();
    await medicalReportsBox.clear();
    await messagesBox.clear();
    await usersBox.clear();
  }
}
