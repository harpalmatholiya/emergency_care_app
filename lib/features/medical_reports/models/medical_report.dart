import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'medical_report.g.dart';

@HiveType(typeId: 5)
class MedicalReport extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String patientName;

  @HiveField(2)
  final String diagnosis;

  @HiveField(3)
  final Map<String, dynamic> vitals;

  @HiveField(4)
  final String nurseId;

  @HiveField(5)
  final String nurseName;

  @HiveField(6)
  final String doctorId;

  @HiveField(7)
  final String doctorName;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final bool isSynced;

  @HiveField(10)
  final String? notes;

  MedicalReport({
    required this.id,
    required this.patientName,
    required this.diagnosis,
    required this.vitals,
    required this.nurseId,
    required this.nurseName,
    required this.doctorId,
    required this.doctorName,
    required this.createdAt,
    this.isSynced = false,
    this.notes,
  });

  factory MedicalReport.create({
    required String patientName,
    required String diagnosis,
    required Map<String, dynamic> vitals,
    required String nurseId,
    required String nurseName,
    required String doctorId,
    required String doctorName,
    String? notes,
  }) {
    return MedicalReport(
      id: const Uuid().v4(),
      patientName: patientName,
      diagnosis: diagnosis,
      vitals: vitals,
      nurseId: nurseId,
      nurseName: nurseName,
      doctorId: doctorId,
      doctorName: doctorName,
      createdAt: DateTime.now(),
      notes: notes,
    );
  }

  MedicalReport copyWith({
    String? id,
    String? patientName,
    String? diagnosis,
    Map<String, dynamic>? vitals,
    String? nurseId,
    String? nurseName,
    String? doctorId,
    String? doctorName,
    DateTime? createdAt,
    bool? isSynced,
    String? notes,
  }) {
    return MedicalReport(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      diagnosis: diagnosis ?? this.diagnosis,
      vitals: vitals ?? this.vitals,
      nurseId: nurseId ?? this.nurseId,
      nurseName: nurseName ?? this.nurseName,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientName': patientName,
      'diagnosis': diagnosis,
      'vitals': vitals,
      'nurseId': nurseId,
      'nurseName': nurseName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'createdAt': createdAt.toIso8601String(),
      'isSynced': isSynced,
      'notes': notes,
    };
  }

  factory MedicalReport.fromJson(Map<String, dynamic> json) {
    return MedicalReport(
      id: json['id'],
      patientName: json['patientName'],
      diagnosis: json['diagnosis'],
      vitals: Map<String, dynamic>.from(json['vitals']),
      nurseId: json['nurseId'],
      nurseName: json['nurseName'],
      doctorId: json['doctorId'],
      doctorName: json['doctorName'],
      createdAt: DateTime.parse(json['createdAt']),
      isSynced: json['isSynced'] ?? false,
      notes: json['notes'],
    );
  }
}
