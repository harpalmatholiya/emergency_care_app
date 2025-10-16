import 'package:flutter/foundation.dart';
import '../../../core/database/hive_service.dart';
import '../models/medical_report.dart';

class MedicalReportsProvider extends ChangeNotifier {
  List<MedicalReport> _medicalReports = [];
  bool _isLoading = false;
  String? _error;

  List<MedicalReport> get medicalReports => _medicalReports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<MedicalReport> get pendingSyncReports =>
      _medicalReports.where((report) => !report.isSynced).toList();

  Future<void> loadMedicalReports() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final reportsBox = HiveService.medicalReportsBox;
      final reportsData = reportsBox.values.toList();
      _medicalReports = reportsData.cast<MedicalReport>().toList();

      // Sort by creation date (newest first)
      _medicalReports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = 'Failed to load medical reports: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMedicalReport(MedicalReport medicalReport) async {
    try {
      final reportsBox = HiveService.medicalReportsBox;
      await reportsBox.put(medicalReport.id, medicalReport);

      _medicalReports.insert(0, medicalReport);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add medical report: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> updateMedicalReport(MedicalReport medicalReport) async {
    try {
      final reportsBox = HiveService.medicalReportsBox;
      await reportsBox.put(medicalReport.id, medicalReport);

      final index =
          _medicalReports.indexWhere((report) => report.id == medicalReport.id);
      if (index != -1) {
        _medicalReports[index] = medicalReport;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update medical report: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> deleteMedicalReport(String id) async {
    try {
      final reportsBox = HiveService.medicalReportsBox;
      await reportsBox.delete(id);

      _medicalReports.removeWhere((report) => report.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete medical report: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  MedicalReport? getMedicalReportById(String id) {
    try {
      return _medicalReports.firstWhere((report) => report.id == id);
    } catch (e) {
      return null;
    }
  }

  List<MedicalReport> getMedicalReportsByNurse(String nurseId) {
    return _medicalReports
        .where((report) => report.nurseId == nurseId)
        .toList();
  }

  List<MedicalReport> getMedicalReportsByDoctor(String doctorId) {
    return _medicalReports
        .where((report) => report.doctorId == doctorId)
        .toList();
  }

  List<MedicalReport> getMedicalReportsByPatient(String patientName) {
    return _medicalReports
        .where((report) => report.patientName
            .toLowerCase()
            .contains(patientName.toLowerCase()))
        .toList();
  }

  Future<void> markAsSynced(String id) async {
    final medicalReport = getMedicalReportById(id);
    if (medicalReport != null) {
      final updatedReport = medicalReport.copyWith(isSynced: true);
      await updateMedicalReport(updatedReport);
    }
  }
}
