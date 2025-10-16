class AppConstants {
  // Database Box Names
  static const String emergencyCasesBox = 'emergency_cases';
  static const String medicalReportsBox = 'medical_reports';
  static const String messagesBox = 'messages';
  static const String usersBox = 'users';

  // Emergency Types
  static const List<String> emergencyTypes = [
    'Cardiac Arrest',
    'Trauma',
    'Respiratory Distress',
    'Stroke',
    'Seizure',
    'Allergic Reaction',
    'Drug Overdose',
    'Bleeding',
    'Burn',
    'Other',
  ];

  // Doctor Names (Predefined)
  static const List<String> doctorNames = [
    'Dr. Sarah Johnson',
    'Dr. Michael Chen',
    'Dr. Emily Rodriguez',
    'Dr. David Thompson',
    'Dr. Lisa Park',
  ];

  // Nurse Names (Predefined)
  static const List<String> nurseNames = [
    'Nurse Amanda Wilson',
    'Nurse James Brown',
    'Nurse Maria Garcia',
    'Nurse Robert Taylor',
    'Nurse Jennifer Davis',
  ];

  // API Endpoints (for sync simulation)
  static const String baseUrl = 'https://api.emergencycare.com';
  static const String syncEndpoint = '/sync';

  // Notification IDs
  static const int emergencyNotificationId = 1001;
  static const int reportNotificationId = 1002;
  static const int messageNotificationId = 1003;
}
