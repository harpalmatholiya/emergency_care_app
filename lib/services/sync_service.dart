import 'package:flutter/foundation.dart';
import '../features/emergency_cases/models/emergency_case.dart';
import '../features/medical_reports/models/medical_report.dart';
import '../features/messaging/models/message.dart';

class SyncService extends ChangeNotifier {
  bool _isSyncing = false;
  String? _lastSyncTime;
  int _pendingItems = 0;

  bool get isSyncing => _isSyncing;
  String? get lastSyncTime => _lastSyncTime;
  int get pendingItems => _pendingItems;

  // Simulate sync with backend
  Future<bool> syncAllData({
    required List<EmergencyCase> emergencyCases,
    required List<MedicalReport> medicalReports,
    required List<Message> messages,
  }) async {
    if (_isSyncing) return false;

    _isSyncing = true;
    notifyListeners();

    try {
      _pendingItems =
          emergencyCases.length + medicalReports.length + messages.length;

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      // Simulate sync process
      bool allSynced = true;

      // Sync emergency cases
      for (final emergencyCase in emergencyCases) {
        if (await _syncEmergencyCase(emergencyCase)) {
          _pendingItems--;
        } else {
          allSynced = false;
        }
      }

      // Sync medical reports
      for (final medicalReport in medicalReports) {
        if (await _syncMedicalReport(medicalReport)) {
          _pendingItems--;
        } else {
          allSynced = false;
        }
      }

      // Sync messages
      for (final message in messages) {
        if (await _syncMessage(message)) {
          _pendingItems--;
        } else {
          allSynced = false;
        }
      }

      _lastSyncTime = DateTime.now().toIso8601String();

      return allSynced;
    } catch (e) {
      debugPrint('Sync error: $e');
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<bool> _syncEmergencyCase(EmergencyCase emergencyCase) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      // Simulate 90% success rate
      final success = DateTime.now().millisecond % 10 != 0;

      if (success) {
        debugPrint('Synced emergency case: ${emergencyCase.id}');
      } else {
        debugPrint('Failed to sync emergency case: ${emergencyCase.id}');
      }

      return success;
    } catch (e) {
      debugPrint('Error syncing emergency case: $e');
      return false;
    }
  }

  Future<bool> _syncMedicalReport(MedicalReport medicalReport) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      // Simulate 90% success rate
      final success = DateTime.now().millisecond % 10 != 0;

      if (success) {
        debugPrint('Synced medical report: ${medicalReport.id}');
      } else {
        debugPrint('Failed to sync medical report: ${medicalReport.id}');
      }

      return success;
    } catch (e) {
      debugPrint('Error syncing medical report: $e');
      return false;
    }
  }

  Future<bool> _syncMessage(Message message) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 300));

      // Simulate 95% success rate (messages are more critical)
      final success = DateTime.now().millisecond % 20 != 0;

      if (success) {
        debugPrint('Synced message: ${message.id}');
      } else {
        debugPrint('Failed to sync message: ${message.id}');
      }

      return success;
    } catch (e) {
      debugPrint('Error syncing message: $e');
      return false;
    }
  }

  // Simulate real-time message delivery
  Future<void> simulateMessageDelivery(Message message) async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint('Message delivered: ${message.id} to ${message.receiverName}');
  }

  void updatePendingItems(int count) {
    _pendingItems = count;
    notifyListeners();
  }

  void resetSyncStatus() {
    _lastSyncTime = null;
    _pendingItems = 0;
    notifyListeners();
  }
}
