import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/constants/app_constants.dart';

class NotificationService extends ChangeNotifier {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _isInitialized = true;
      debugPrint('Notification service initialized');
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Handle notification tap
  }

  Future<void> showEmergencyCaseNotification({
    required String patientName,
    required String emergencyType,
    required String location,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'emergency_cases',
        'Emergency Cases',
        channelDescription: 'Notifications for new emergency cases',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        AppConstants.emergencyNotificationId,
        '🚨 New Emergency Case',
        '$patientName - $emergencyType at $location',
        notificationDetails,
        payload: 'emergency_case',
      );

      debugPrint('Emergency notification shown');
    } catch (e) {
      debugPrint('Error showing emergency notification: $e');
    }
  }

  Future<void> showMedicalReportNotification({
    required String patientName,
    required String nurseName,
    required String doctorName,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'medical_reports',
        'Medical Reports',
        channelDescription: 'Notifications for medical reports',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        AppConstants.reportNotificationId,
        '📋 New Medical Report',
        '$patientName - Report from $nurseName to $doctorName',
        notificationDetails,
        payload: 'medical_report',
      );

      debugPrint('Medical report notification shown');
    } catch (e) {
      debugPrint('Error showing medical report notification: $e');
    }
  }

  Future<void> showMessageNotification({
    required String senderName,
    required String messageContent,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'messages',
        'Messages',
        channelDescription: 'Notifications for new messages',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        AppConstants.messageNotificationId,
        '💬 New Message from $senderName',
        messageContent.length > 50
            ? '${messageContent.substring(0, 50)}...'
            : messageContent,
        notificationDetails,
        payload: 'message',
      );

      debugPrint('Message notification shown');
    } catch (e) {
      debugPrint('Error showing message notification: $e');
    }
  }

  Future<void> showSyncNotification({
    required String message,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'sync',
        'Data Sync',
        channelDescription: 'Notifications for data synchronization',
        importance: Importance.low,
        priority: Priority.low,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: false,
        presentBadge: true,
        presentSound: false,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        9999, // Use a different ID for sync notifications
        '🔄 Sync Update',
        message,
        notificationDetails,
        payload: 'sync',
      );

      debugPrint('Sync notification shown: $message');
    } catch (e) {
      debugPrint('Error showing sync notification: $e');
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
    } catch (e) {
      debugPrint('Error canceling notification: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
    } catch (e) {
      debugPrint('Error canceling all notifications: $e');
    }
  }
}
