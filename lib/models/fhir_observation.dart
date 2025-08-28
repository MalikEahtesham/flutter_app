import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'fhir_observation.g.dart';

/// FHIR Observation Resource Model
/// Based on FHIR R4 Observation Resource specification
@HiveType(typeId: 4)
@JsonSerializable()
class FhirObservation extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String resourceType;

  @HiveField(2)
  final String status;

  @HiveField(3)
  final CodeableConcept? category;

  @HiveField(4)
  final CodeableConcept code;

  @HiveField(5)
  final String subject; // Reference to Patient

  @HiveField(6)
  final DateTime? effectiveDateTime;

  @HiveField(7)
  final ObservationValue? valueQuantity;

  @HiveField(8)
  final String? valueString;

  @HiveField(9)
  final CodeableConcept? valueCodeableConcept;

  @HiveField(10)
  final String? interpretation;

  @HiveField(11)
  final List<ObservationComponent>? component;

  @HiveField(12)
  final DateTime? lastUpdated;

  const FhirObservation({
    required this.id,
    this.resourceType = 'Observation',
    required this.status,
    this.category,
    required this.code,
    required this.subject,
    this.effectiveDateTime,
    this.valueQuantity,
    this.valueString,
    this.valueCodeableConcept,
    this.interpretation,
    this.component,
    this.lastUpdated,
  });

  factory FhirObservation.fromJson(Map<String, dynamic> json) =>
      _$FhirObservationFromJson(json);

  Map<String, dynamic> toJson() => _$FhirObservationToJson(this);

  FhirObservation copyWith({
    String? id,
    String? resourceType,
    String? status,
    CodeableConcept? category,
    CodeableConcept? code,
    String? subject,
    DateTime? effectiveDateTime,
    ObservationValue? valueQuantity,
    String? valueString,
    CodeableConcept? valueCodeableConcept,
    String? interpretation,
    List<ObservationComponent>? component,
    DateTime? lastUpdated,
  }) {
    return FhirObservation(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      status: status ?? this.status,
      category: category ?? this.category,
      code: code ?? this.code,
      subject: subject ?? this.subject,
      effectiveDateTime: effectiveDateTime ?? this.effectiveDateTime,
      valueQuantity: valueQuantity ?? this.valueQuantity,
      valueString: valueString ?? this.valueString,
      valueCodeableConcept: valueCodeableConcept ?? this.valueCodeableConcept,
      interpretation: interpretation ?? this.interpretation,
      component: component ?? this.component,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  String get displayName => code.display ?? code.text ?? 'Unknown Observation';

  String get displayValue {
    if (valueQuantity != null) {
      return '${valueQuantity!.value} ${valueQuantity!.unit ?? ''}';
    }
    if (valueString != null) {
      return valueString!;
    }
    if (valueCodeableConcept != null) {
      return valueCodeableConcept!.display ?? valueCodeableConcept!.text ?? '';
    }
    return 'No value';
  }

  @override
  List<Object?> get props => [
        id,
        resourceType,
        status,
        category,
        code,
        subject,
        effectiveDateTime,
        valueQuantity,
        valueString,
        valueCodeableConcept,
        interpretation,
        component,
        lastUpdated,
      ];
}

@HiveType(typeId: 5)
@JsonSerializable()
class CodeableConcept extends Equatable {
  @HiveField(0)
  final List<Coding>? coding;

  @HiveField(1)
  final String? text;

  @HiveField(2)
  final String? display;

  const CodeableConcept({
    this.coding,
    this.text,
    this.display,
  });

  factory CodeableConcept.fromJson(Map<String, dynamic> json) =>
      _$CodeableConceptFromJson(json);

  Map<String, dynamic> toJson() => _$CodeableConceptToJson(this);

  @override
  List<Object?> get props => [coding, text, display];
}

@HiveType(typeId: 6)
@JsonSerializable()
class Coding extends Equatable {
  @HiveField(0)
  final String? system;

  @HiveField(1)
  final String? code;

  @HiveField(2)
  final String? display;

  const Coding({
    this.system,
    this.code,
    this.display,
  });

  factory Coding.fromJson(Map<String, dynamic> json) => _$CodingFromJson(json);

  Map<String, dynamic> toJson() => _$CodingToJson(this);

  @override
  List<Object?> get props => [system, code, display];
}

@HiveType(typeId: 7)
@JsonSerializable()
class ObservationValue extends Equatable {
  @HiveField(0)
  final double value;

  @HiveField(1)
  final String? unit;

  @HiveField(2)
  final String? system;

  @HiveField(3)
  final String? code;

  const ObservationValue({
    required this.value,
    this.unit,
    this.system,
    this.code,
  });

  factory ObservationValue.fromJson(Map<String, dynamic> json) =>
      _$ObservationValueFromJson(json);

  Map<String, dynamic> toJson() => _$ObservationValueToJson(this);

  @override
  List<Object?> get props => [value, unit, system, code];
}

@HiveType(typeId: 8)
@JsonSerializable()
class ObservationComponent extends Equatable {
  @HiveField(0)
  final CodeableConcept code;

  @HiveField(1)
  final ObservationValue? valueQuantity;

  @HiveField(2)
  final String? valueString;

  @HiveField(3)
  final CodeableConcept? valueCodeableConcept;

  const ObservationComponent({
    required this.code,
    this.valueQuantity,
    this.valueString,
    this.valueCodeableConcept,
  });

  factory ObservationComponent.fromJson(Map<String, dynamic> json) =>
      _$ObservationComponentFromJson(json);

  Map<String, dynamic> toJson() => _$ObservationComponentToJson(this);

  @override
  List<Object?> get props => [code, valueQuantity, valueString, valueCodeableConcept];
}
