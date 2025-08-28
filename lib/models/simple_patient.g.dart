// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'simple_patient.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SimplePatientAdapter extends TypeAdapter<SimplePatient> {
  @override
  final int typeId = 10;

  @override
  SimplePatient read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SimplePatient(
      id: fields[0] as String,
      firstName: fields[1] as String,
      lastName: fields[2] as String,
      dateOfBirth: fields[3] as DateTime,
      gender: fields[4] as String,
      phoneNumber: fields[5] as String?,
      email: fields[6] as String?,
      address: fields[7] as String?,
      emergencyContact: fields[8] as String?,
      emergencyContactPhone: fields[9] as String?,
      allergies: (fields[10] as List?)?.cast<String>(),
      medications: (fields[11] as List?)?.cast<String>(),
      bloodType: fields[12] as String?,
      createdAt: fields[13] as DateTime,
      updatedAt: fields[14] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SimplePatient obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.dateOfBirth)
      ..writeByte(4)
      ..write(obj.gender)
      ..writeByte(5)
      ..write(obj.phoneNumber)
      ..writeByte(6)
      ..write(obj.email)
      ..writeByte(7)
      ..write(obj.address)
      ..writeByte(8)
      ..write(obj.emergencyContact)
      ..writeByte(9)
      ..write(obj.emergencyContactPhone)
      ..writeByte(10)
      ..write(obj.allergies)
      ..writeByte(11)
      ..write(obj.medications)
      ..writeByte(12)
      ..write(obj.bloodType)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SimplePatientAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
