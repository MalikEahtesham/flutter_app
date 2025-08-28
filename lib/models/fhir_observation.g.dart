// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fhir_observation.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FhirObservationAdapter extends TypeAdapter<FhirObservation> {
  @override
  final int typeId = 4;

  @override
  FhirObservation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FhirObservation(
      id: fields[0] as String,
      resourceType: fields[1] as String,
      status: fields[2] as String,
      category: fields[3] as CodeableConcept?,
      code: fields[4] as CodeableConcept,
      subject: fields[5] as String,
      effectiveDateTime: fields[6] as DateTime?,
      valueQuantity: fields[7] as ObservationValue?,
      valueString: fields[8] as String?,
      valueCodeableConcept: fields[9] as CodeableConcept?,
      interpretation: fields[10] as String?,
      component: (fields[11] as List?)?.cast<ObservationComponent>(),
      lastUpdated: fields[12] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FhirObservation obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.resourceType)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.code)
      ..writeByte(5)
      ..write(obj.subject)
      ..writeByte(6)
      ..write(obj.effectiveDateTime)
      ..writeByte(7)
      ..write(obj.valueQuantity)
      ..writeByte(8)
      ..write(obj.valueString)
      ..writeByte(9)
      ..write(obj.valueCodeableConcept)
      ..writeByte(10)
      ..write(obj.interpretation)
      ..writeByte(11)
      ..write(obj.component)
      ..writeByte(12)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FhirObservationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CodeableConceptAdapter extends TypeAdapter<CodeableConcept> {
  @override
  final int typeId = 5;

  @override
  CodeableConcept read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CodeableConcept(
      coding: (fields[0] as List?)?.cast<Coding>(),
      text: fields[1] as String?,
      display: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CodeableConcept obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.coding)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.display);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CodeableConceptAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CodingAdapter extends TypeAdapter<Coding> {
  @override
  final int typeId = 6;

  @override
  Coding read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Coding(
      system: fields[0] as String?,
      code: fields[1] as String?,
      display: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Coding obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.system)
      ..writeByte(1)
      ..write(obj.code)
      ..writeByte(2)
      ..write(obj.display);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CodingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ObservationValueAdapter extends TypeAdapter<ObservationValue> {
  @override
  final int typeId = 7;

  @override
  ObservationValue read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ObservationValue(
      value: fields[0] as double,
      unit: fields[1] as String?,
      system: fields[2] as String?,
      code: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ObservationValue obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.value)
      ..writeByte(1)
      ..write(obj.unit)
      ..writeByte(2)
      ..write(obj.system)
      ..writeByte(3)
      ..write(obj.code);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ObservationValueAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ObservationComponentAdapter extends TypeAdapter<ObservationComponent> {
  @override
  final int typeId = 8;

  @override
  ObservationComponent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ObservationComponent(
      code: fields[0] as CodeableConcept,
      valueQuantity: fields[1] as ObservationValue?,
      valueString: fields[2] as String?,
      valueCodeableConcept: fields[3] as CodeableConcept?,
    );
  }

  @override
  void write(BinaryWriter writer, ObservationComponent obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.code)
      ..writeByte(1)
      ..write(obj.valueQuantity)
      ..writeByte(2)
      ..write(obj.valueString)
      ..writeByte(3)
      ..write(obj.valueCodeableConcept);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ObservationComponentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FhirObservation _$FhirObservationFromJson(Map<String, dynamic> json) =>
    FhirObservation(
      id: json['id'] as String,
      resourceType: json['resourceType'] as String? ?? 'Observation',
      status: json['status'] as String,
      category: json['category'] == null
          ? null
          : CodeableConcept.fromJson(json['category'] as Map<String, dynamic>),
      code: CodeableConcept.fromJson(json['code'] as Map<String, dynamic>),
      subject: json['subject'] as String,
      effectiveDateTime: json['effectiveDateTime'] == null
          ? null
          : DateTime.parse(json['effectiveDateTime'] as String),
      valueQuantity: json['valueQuantity'] == null
          ? null
          : ObservationValue.fromJson(
              json['valueQuantity'] as Map<String, dynamic>),
      valueString: json['valueString'] as String?,
      valueCodeableConcept: json['valueCodeableConcept'] == null
          ? null
          : CodeableConcept.fromJson(
              json['valueCodeableConcept'] as Map<String, dynamic>),
      interpretation: json['interpretation'] as String?,
      component: (json['component'] as List<dynamic>?)
          ?.map((e) => ObservationComponent.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$FhirObservationToJson(FhirObservation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'resourceType': instance.resourceType,
      'status': instance.status,
      'category': instance.category,
      'code': instance.code,
      'subject': instance.subject,
      'effectiveDateTime': instance.effectiveDateTime?.toIso8601String(),
      'valueQuantity': instance.valueQuantity,
      'valueString': instance.valueString,
      'valueCodeableConcept': instance.valueCodeableConcept,
      'interpretation': instance.interpretation,
      'component': instance.component,
      'lastUpdated': instance.lastUpdated?.toIso8601String(),
    };

CodeableConcept _$CodeableConceptFromJson(Map<String, dynamic> json) =>
    CodeableConcept(
      coding: (json['coding'] as List<dynamic>?)
          ?.map((e) => Coding.fromJson(e as Map<String, dynamic>))
          .toList(),
      text: json['text'] as String?,
      display: json['display'] as String?,
    );

Map<String, dynamic> _$CodeableConceptToJson(CodeableConcept instance) =>
    <String, dynamic>{
      'coding': instance.coding,
      'text': instance.text,
      'display': instance.display,
    };

Coding _$CodingFromJson(Map<String, dynamic> json) => Coding(
      system: json['system'] as String?,
      code: json['code'] as String?,
      display: json['display'] as String?,
    );

Map<String, dynamic> _$CodingToJson(Coding instance) => <String, dynamic>{
      'system': instance.system,
      'code': instance.code,
      'display': instance.display,
    };

ObservationValue _$ObservationValueFromJson(Map<String, dynamic> json) =>
    ObservationValue(
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String?,
      system: json['system'] as String?,
      code: json['code'] as String?,
    );

Map<String, dynamic> _$ObservationValueToJson(ObservationValue instance) =>
    <String, dynamic>{
      'value': instance.value,
      'unit': instance.unit,
      'system': instance.system,
      'code': instance.code,
    };

ObservationComponent _$ObservationComponentFromJson(
        Map<String, dynamic> json) =>
    ObservationComponent(
      code: CodeableConcept.fromJson(json['code'] as Map<String, dynamic>),
      valueQuantity: json['valueQuantity'] == null
          ? null
          : ObservationValue.fromJson(
              json['valueQuantity'] as Map<String, dynamic>),
      valueString: json['valueString'] as String?,
      valueCodeableConcept: json['valueCodeableConcept'] == null
          ? null
          : CodeableConcept.fromJson(
              json['valueCodeableConcept'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ObservationComponentToJson(
        ObservationComponent instance) =>
    <String, dynamic>{
      'code': instance.code,
      'valueQuantity': instance.valueQuantity,
      'valueString': instance.valueString,
      'valueCodeableConcept': instance.valueCodeableConcept,
    };
