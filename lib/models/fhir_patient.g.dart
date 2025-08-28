// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fhir_patient.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FhirPatientAdapter extends TypeAdapter<FhirPatient> {
  @override
  final int typeId = 0;

  @override
  FhirPatient read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FhirPatient(
      id: fields[0] as String,
      resourceType: fields[1] as String,
      name: (fields[2] as List?)?.cast<PatientName>(),
      gender: fields[3] as String?,
      birthDate: fields[4] as String?,
      telecom: (fields[5] as List?)?.cast<ContactPoint>(),
      address: (fields[6] as List?)?.cast<Address>(),
      active: fields[7] as bool?,
      managingOrganization: fields[8] as String?,
      lastUpdated: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FhirPatient obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.resourceType)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.gender)
      ..writeByte(4)
      ..write(obj.birthDate)
      ..writeByte(5)
      ..write(obj.telecom)
      ..writeByte(6)
      ..write(obj.address)
      ..writeByte(7)
      ..write(obj.active)
      ..writeByte(8)
      ..write(obj.managingOrganization)
      ..writeByte(9)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FhirPatientAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PatientNameAdapter extends TypeAdapter<PatientName> {
  @override
  final int typeId = 1;

  @override
  PatientName read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PatientName(
      use: fields[0] as String?,
      family: fields[1] as String?,
      given: (fields[2] as List?)?.cast<String>(),
      prefix: (fields[3] as List?)?.cast<String>(),
      suffix: (fields[4] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, PatientName obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.use)
      ..writeByte(1)
      ..write(obj.family)
      ..writeByte(2)
      ..write(obj.given)
      ..writeByte(3)
      ..write(obj.prefix)
      ..writeByte(4)
      ..write(obj.suffix);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PatientNameAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContactPointAdapter extends TypeAdapter<ContactPoint> {
  @override
  final int typeId = 2;

  @override
  ContactPoint read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContactPoint(
      system: fields[0] as String?,
      value: fields[1] as String?,
      use: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ContactPoint obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.system)
      ..writeByte(1)
      ..write(obj.value)
      ..writeByte(2)
      ..write(obj.use);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactPointAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AddressAdapter extends TypeAdapter<Address> {
  @override
  final int typeId = 3;

  @override
  Address read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Address(
      use: fields[0] as String?,
      type: fields[1] as String?,
      line: (fields[2] as List?)?.cast<String>(),
      city: fields[3] as String?,
      state: fields[4] as String?,
      postalCode: fields[5] as String?,
      country: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Address obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.use)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.line)
      ..writeByte(3)
      ..write(obj.city)
      ..writeByte(4)
      ..write(obj.state)
      ..writeByte(5)
      ..write(obj.postalCode)
      ..writeByte(6)
      ..write(obj.country);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FhirPatient _$FhirPatientFromJson(Map<String, dynamic> json) => FhirPatient(
      id: json['id'] as String,
      resourceType: json['resourceType'] as String? ?? 'Patient',
      name: (json['name'] as List<dynamic>?)
          ?.map((e) => PatientName.fromJson(e as Map<String, dynamic>))
          .toList(),
      gender: json['gender'] as String?,
      birthDate: json['birthDate'] as String?,
      telecom: (json['telecom'] as List<dynamic>?)
          ?.map((e) => ContactPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      address: (json['address'] as List<dynamic>?)
          ?.map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList(),
      active: json['active'] as bool? ?? true,
      managingOrganization: json['managingOrganization'] as String?,
      lastUpdated: json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$FhirPatientToJson(FhirPatient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'resourceType': instance.resourceType,
      'name': instance.name,
      'gender': instance.gender,
      'birthDate': instance.birthDate,
      'telecom': instance.telecom,
      'address': instance.address,
      'active': instance.active,
      'managingOrganization': instance.managingOrganization,
      'lastUpdated': instance.lastUpdated?.toIso8601String(),
    };

PatientName _$PatientNameFromJson(Map<String, dynamic> json) => PatientName(
      use: json['use'] as String?,
      family: json['family'] as String?,
      given:
          (json['given'] as List<dynamic>?)?.map((e) => e as String).toList(),
      prefix:
          (json['prefix'] as List<dynamic>?)?.map((e) => e as String).toList(),
      suffix:
          (json['suffix'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );

Map<String, dynamic> _$PatientNameToJson(PatientName instance) =>
    <String, dynamic>{
      'use': instance.use,
      'family': instance.family,
      'given': instance.given,
      'prefix': instance.prefix,
      'suffix': instance.suffix,
    };

ContactPoint _$ContactPointFromJson(Map<String, dynamic> json) => ContactPoint(
      system: json['system'] as String?,
      value: json['value'] as String?,
      use: json['use'] as String?,
    );

Map<String, dynamic> _$ContactPointToJson(ContactPoint instance) =>
    <String, dynamic>{
      'system': instance.system,
      'value': instance.value,
      'use': instance.use,
    };

Address _$AddressFromJson(Map<String, dynamic> json) => Address(
      use: json['use'] as String?,
      type: json['type'] as String?,
      line: (json['line'] as List<dynamic>?)?.map((e) => e as String).toList(),
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: json['postalCode'] as String?,
      country: json['country'] as String?,
    );

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
      'use': instance.use,
      'type': instance.type,
      'line': instance.line,
      'city': instance.city,
      'state': instance.state,
      'postalCode': instance.postalCode,
      'country': instance.country,
    };
