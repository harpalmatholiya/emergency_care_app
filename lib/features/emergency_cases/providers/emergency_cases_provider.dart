import 'package:flutter/foundation.dart';
import '../../../core/database/hive_service.dart';
import '../models/emergency_case.dart';

class EmergencyCasesProvider extends ChangeNotifier {
  List<EmergencyCase> _emergencyCases = [];
  bool _isLoading = false;
  String? _error;

  List<EmergencyCase> get emergencyCases => _emergencyCases;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<EmergencyCase> get pendingSyncCases =>
      _emergencyCases.where((case_) => !case_.isSynced).toList();

  Future<void> loadEmergencyCases() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final casesBox = HiveService.emergencyCasesBox;
      final casesData = casesBox.values.toList();
      _emergencyCases = casesData.cast<EmergencyCase>().toList();

      // Sort by creation date (newest first)
      _emergencyCases.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = 'Failed to load emergency cases: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEmergencyCase(EmergencyCase emergencyCase) async {
    try {
      final casesBox = HiveService.emergencyCasesBox;
      await casesBox.put(emergencyCase.id, emergencyCase);

      _emergencyCases.insert(0, emergencyCase);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add emergency case: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> updateEmergencyCase(EmergencyCase emergencyCase) async {
    try {
      final casesBox = HiveService.emergencyCasesBox;
      await casesBox.put(emergencyCase.id, emergencyCase);

      final index =
          _emergencyCases.indexWhere((case_) => case_.id == emergencyCase.id);
      if (index != -1) {
        _emergencyCases[index] = emergencyCase;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update emergency case: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> deleteEmergencyCase(String id) async {
    try {
      final casesBox = HiveService.emergencyCasesBox;
      await casesBox.delete(id);

      _emergencyCases.removeWhere((case_) => case_.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete emergency case: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  EmergencyCase? getEmergencyCaseById(String id) {
    try {
      return _emergencyCases.firstWhere((case_) => case_.id == id);
    } catch (e) {
      return null;
    }
  }

  List<EmergencyCase> getEmergencyCasesByType(EmergencyType type) {
    return _emergencyCases
        .where((case_) => case_.emergencyType == type)
        .toList();
  }

  List<EmergencyCase> getEmergencyCasesByCreator(String creatorId) {
    return _emergencyCases
        .where((case_) => case_.createdBy == creatorId)
        .toList();
  }

  Future<void> markAsSynced(String id) async {
    final emergencyCase = getEmergencyCaseById(id);
    if (emergencyCase != null) {
      final updatedCase = emergencyCase.copyWith(isSynced: true);
      await updateEmergencyCase(updatedCase);
    }
  }

  Future<void> assignDoctor(String emergencyCaseId, String doctorId) async {
    final emergencyCase = getEmergencyCaseById(emergencyCaseId);
    if (emergencyCase != null) {
      final updatedCase = emergencyCase.copyWith(assignedDoctor: doctorId);
      await updateEmergencyCase(updatedCase);
    }
  }
}
