// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_case.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EmergencyCaseAdapter extends TypeAdapter<EmergencyCase> {
  @override
  final int typeId = 1;

  @override
  EmergencyCase read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EmergencyCase(
      id: fields[0] as String,
      patientName: fields[1] as String,
      emergencyType: fields[2] as EmergencyType,
      location: fields[3] as String,
      description: fields[4] as String,
      createdAt: fields[5] as DateTime,
      createdBy: fields[6] as String,
      isSynced: fields[7] as bool,
      assignedDoctor: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EmergencyCase obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.patientName)
      ..writeByte(2)
      ..write(obj.emergencyType)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.createdBy)
      ..writeByte(7)
      ..write(obj.isSynced)
      ..writeByte(8)
      ..write(obj.assignedDoctor);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmergencyCaseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EmergencyTypeAdapter extends TypeAdapter<EmergencyType> {
  @override
  final int typeId = 0;

  @override
  EmergencyType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return EmergencyType.cardiacArrest;
      case 1:
        return EmergencyType.trauma;
      case 2:
        return EmergencyType.respiratoryDistress;
      case 3:
        return EmergencyType.stroke;
      case 4:
        return EmergencyType.seizure;
      case 5:
        return EmergencyType.allergicReaction;
      case 6:
        return EmergencyType.drugOverdose;
      case 7:
        return EmergencyType.bleeding;
      case 8:
        return EmergencyType.burn;
      case 9:
        return EmergencyType.other;
      default:
        return EmergencyType.cardiacArrest;
    }
  }

  @override
  void write(BinaryWriter writer, EmergencyType obj) {
    switch (obj) {
      case EmergencyType.cardiacArrest:
        writer.writeByte(0);
        break;
      case EmergencyType.trauma:
        writer.writeByte(1);
        break;
      case EmergencyType.respiratoryDistress:
        writer.writeByte(2);
        break;
      case EmergencyType.stroke:
        writer.writeByte(3);
        break;
      case EmergencyType.seizure:
        writer.writeByte(4);
        break;
      case EmergencyType.allergicReaction:
        writer.writeByte(5);
        break;
      case EmergencyType.drugOverdose:
        writer.writeByte(6);
        break;
      case EmergencyType.bleeding:
        writer.writeByte(7);
        break;
      case EmergencyType.burn:
        writer.writeByte(8);
        break;
      case EmergencyType.other:
        writer.writeByte(9);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmergencyTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
