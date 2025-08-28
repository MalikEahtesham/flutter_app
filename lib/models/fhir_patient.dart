import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'fhir_patient.g.dart';

/// FHIR Patient Resource Model
/// Based on FHIR R4 Patient Resource specification
@HiveType(typeId: 0)
@JsonSerializable()
class FhirPatient extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String resourceType;

  @HiveField(2)
  final List<PatientName>? name;

  @HiveField(3)
  final String? gender;

  @HiveField(4)
  final String? birthDate;

  @HiveField(5)
  final List<ContactPoint>? telecom;

  @HiveField(6)
  final List<Address>? address;

  @HiveField(7)
  final bool? active;

  @HiveField(8)
  final String? managingOrganization;

  @HiveField(9)
  final DateTime? lastUpdated;

  const FhirPatient({
    required this.id,
    this.resourceType = 'Patient',
    this.name,
    this.gender,
    this.birthDate,
    this.telecom,
    this.address,
    this.active = true,
    this.managingOrganization,
    this.lastUpdated,
  });

  factory FhirPatient.fromJson(Map<String, dynamic> json) =>
      _$FhirPatientFromJson(json);

  Map<String, dynamic> toJson() => _$FhirPatientToJson(this);

  FhirPatient copyWith({
    String? id,
    String? resourceType,
    List<PatientName>? name,
    String? gender,
    String? birthDate,
    List<ContactPoint>? telecom,
    List<Address>? address,
    bool? active,
    String? managingOrganization,
    DateTime? lastUpdated,
  }) {
    return FhirPatient(
      id: id ?? this.id,
      resourceType: resourceType ?? this.resourceType,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      telecom: telecom ?? this.telecom,
      address: address ?? this.address,
      active: active ?? this.active,
      managingOrganization: managingOrganization ?? this.managingOrganization,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  String get displayName {
    if (name != null && name!.isNotEmpty) {
      final firstName = name!.first;
      final given = firstName.given?.join(' ') ?? '';
      final family = firstName.family ?? '';
      return '$given $family'.trim();
    }
    return 'Unknown Patient';
  }

  @override
  List<Object?> get props => [
        id,
        resourceType,
        name,
        gender,
        birthDate,
        telecom,
        address,
        active,
        managingOrganization,
        lastUpdated,
      ];
}

@HiveType(typeId: 1)
@JsonSerializable()
class PatientName extends Equatable {
  @HiveField(0)
  final String? use;

  @HiveField(1)
  final String? family;

  @HiveField(2)
  final List<String>? given;

  @HiveField(3)
  final List<String>? prefix;

  @HiveField(4)
  final List<String>? suffix;

  const PatientName({
    this.use,
    this.family,
    this.given,
    this.prefix,
    this.suffix,
  });

  factory PatientName.fromJson(Map<String, dynamic> json) =>
      _$PatientNameFromJson(json);

  Map<String, dynamic> toJson() => _$PatientNameToJson(this);

  @override
  List<Object?> get props => [use, family, given, prefix, suffix];
}

@HiveType(typeId: 2)
@JsonSerializable()
class ContactPoint extends Equatable {
  @HiveField(0)
  final String? system;

  @HiveField(1)
  final String? value;

  @HiveField(2)
  final String? use;

  const ContactPoint({
    this.system,
    this.value,
    this.use,
  });

  factory ContactPoint.fromJson(Map<String, dynamic> json) =>
      _$ContactPointFromJson(json);

  Map<String, dynamic> toJson() => _$ContactPointToJson(this);

  @override
  List<Object?> get props => [system, value, use];
}

@HiveType(typeId: 3)
@JsonSerializable()
class Address extends Equatable {
  @HiveField(0)
  final String? use;

  @HiveField(1)
  final String? type;

  @HiveField(2)
  final List<String>? line;

  @HiveField(3)
  final String? city;

  @HiveField(4)
  final String? state;

  @HiveField(5)
  final String? postalCode;

  @HiveField(6)
  final String? country;

  const Address({
    this.use,
    this.type,
    this.line,
    this.city,
    this.state,
    this.postalCode,
    this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);

  String get displayAddress {
    final parts = <String>[];
    if (line != null) parts.addAll(line!);
    if (city != null) parts.add(city!);
    if (state != null) parts.add(state!);
    if (postalCode != null) parts.add(postalCode!);
    return parts.join(', ');
  }

  @override
  List<Object?> get props => [use, type, line, city, state, postalCode, country];
}
