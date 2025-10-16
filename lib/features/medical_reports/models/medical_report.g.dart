// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medical_report.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MedicalReportAdapter extends TypeAdapter<MedicalReport> {
  @override
  final int typeId = 5;

  @override
  MedicalReport read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicalReport(
      id: fields[0] as String,
      patientName: fields[1] as String,
      diagnosis: fields[2] as String,
      vitals: (fields[3] as Map).cast<String, dynamic>(),
      nurseId: fields[4] as String,
      nurseName: fields[5] as String,
      doctorId: fields[6] as String,
      doctorName: fields[7] as String,
      createdAt: fields[8] as DateTime,
      isSynced: fields[9] as bool,
      notes: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MedicalReport obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.patientName)
      ..writeByte(2)
      ..write(obj.diagnosis)
      ..writeByte(3)
      ..write(obj.vitals)
      ..writeByte(4)
      ..write(obj.nurseId)
      ..writeByte(5)
      ..write(obj.nurseName)
      ..writeByte(6)
      ..write(obj.doctorId)
      ..writeByte(7)
      ..write(obj.doctorName)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.isSynced)
      ..writeByte(10)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicalReportAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
