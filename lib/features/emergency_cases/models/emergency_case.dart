import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'emergency_case.g.dart';

@HiveType(typeId: 0)
enum EmergencyType {
  @HiveField(0)
  cardiacArrest,
  @HiveField(1)
  trauma,
  @HiveField(2)
  respiratoryDistress,
  @HiveField(3)
  stroke,
  @HiveField(4)
  seizure,
  @HiveField(5)
  allergicReaction,
  @HiveField(6)
  drugOverdose,
  @HiveField(7)
  bleeding,
  @HiveField(8)
  burn,
  @HiveField(9)
  other,
}

@HiveType(typeId: 1)
class EmergencyCase extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String patientName;

  @HiveField(2)
  final EmergencyType emergencyType;

  @HiveField(3)
  final String location;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String createdBy;

  @HiveField(7)
  final bool isSynced;

  @HiveField(8)
  final String? assignedDoctor;

  EmergencyCase({
    required this.id,
    required this.patientName,
    required this.emergencyType,
    required this.location,
    required this.description,
    required this.createdAt,
    required this.createdBy,
    this.isSynced = false,
    this.assignedDoctor,
  });

  factory EmergencyCase.create({
    required String patientName,
    required EmergencyType emergencyType,
    required String location,
    required String description,
    required String createdBy,
    String? assignedDoctor,
  }) {
    return EmergencyCase(
      id: const Uuid().v4(),
      patientName: patientName,
      emergencyType: emergencyType,
      location: location,
      description: description,
      createdAt: DateTime.now(),
      createdBy: createdBy,
      assignedDoctor: assignedDoctor,
    );
  }

  EmergencyCase copyWith({
    String? id,
    String? patientName,
    EmergencyType? emergencyType,
    String? location,
    String? description,
    DateTime? createdAt,
    String? createdBy,
    bool? isSynced,
    String? assignedDoctor,
  }) {
    return EmergencyCase(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      emergencyType: emergencyType ?? this.emergencyType,
      location: location ?? this.location,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      isSynced: isSynced ?? this.isSynced,
      assignedDoctor: assignedDoctor ?? this.assignedDoctor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientName': patientName,
      'emergencyType': emergencyType.name,
      'location': location,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'createdBy': createdBy,
      'isSynced': isSynced,
      'assignedDoctor': assignedDoctor,
    };
  }

  factory EmergencyCase.fromJson(Map<String, dynamic> json) {
    return EmergencyCase(
      id: json['id'],
      patientName: json['patientName'],
      emergencyType: EmergencyType.values.firstWhere(
        (e) => e.name == json['emergencyType'],
      ),
      location: json['location'],
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
      createdBy: json['createdBy'],
      isSynced: json['isSynced'] ?? false,
      assignedDoctor: json['assignedDoctor'],
    );
  }
}

extension EmergencyTypeExtension on EmergencyType {
  String get displayName {
    switch (this) {
      case EmergencyType.cardiacArrest:
        return 'Cardiac Arrest';
      case EmergencyType.trauma:
        return 'Trauma';
      case EmergencyType.respiratoryDistress:
        return 'Respiratory Distress';
      case EmergencyType.stroke:
        return 'Stroke';
      case EmergencyType.seizure:
        return 'Seizure';
      case EmergencyType.allergicReaction:
        return 'Allergic Reaction';
      case EmergencyType.drugOverdose:
        return 'Drug Overdose';
      case EmergencyType.bleeding:
        return 'Bleeding';
      case EmergencyType.burn:
        return 'Burn';
      case EmergencyType.other:
        return 'Other';
    }
  }
}
