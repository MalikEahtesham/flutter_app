import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'simple_patient.g.dart';

@HiveType(typeId: 10)
class SimplePatient extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String firstName;

  @HiveField(2)
  final String lastName;

  @HiveField(3)
  final DateTime dateOfBirth;

  @HiveField(4)
  final String gender;

  @HiveField(5)
  final String? phoneNumber;

  @HiveField(6)
  final String? email;

  @HiveField(7)
  final String? address;

  @HiveField(8)
  final String? emergencyContact;

  @HiveField(9)
  final String? emergencyContactPhone;

  @HiveField(10)
  final List<String>? allergies;

  @HiveField(11)
  final List<String>? medications;

  @HiveField(12)
  final String? bloodType;

  @HiveField(13)
  final DateTime createdAt;

  @HiveField(14)
  final DateTime updatedAt;

  const SimplePatient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.gender,
    this.phoneNumber,
    this.email,
    this.address,
    this.emergencyContact,
    this.emergencyContactPhone,
    this.allergies,
    this.medications,
    this.bloodType,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  SimplePatient copyWith({
    String? id,
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? gender,
    String? phoneNumber,
    String? email,
    String? address,
    String? emergencyContact,
    String? emergencyContactPhone,
    List<String>? allergies,
    List<String>? medications,
    String? bloodType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SimplePatient(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      bloodType: bloodType ?? this.bloodType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'phoneNumber': phoneNumber,
      'email': email,
      'address': address,
      'emergencyContact': emergencyContact,
      'emergencyContactPhone': emergencyContactPhone,
      'allergies': allergies,
      'medications': medications,
      'bloodType': bloodType,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SimplePatient.fromJson(Map<String, dynamic> json) {
    return SimplePatient(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      gender: json['gender'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
      allergies: (json['allergies'] as List<dynamic>?)?.cast<String>(),
      medications: (json['medications'] as List<dynamic>?)?.cast<String>(),
      bloodType: json['bloodType'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        dateOfBirth,
        gender,
        phoneNumber,
        email,
        address,
        emergencyContact,
        emergencyContactPhone,
        allergies,
        medications,
        bloodType,
        createdAt,
        updatedAt,
      ];
}
