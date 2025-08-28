import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'medical_record.g.dart';

@HiveType(typeId: 11)
class MedicalRecord extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String patientId;

  @HiveField(2)
  final String type; // 'vital_signs', 'diagnosis', 'prescription', 'lab_result', 'appointment'

  @HiveField(3)
  final String title;

  @HiveField(4)
  final String? description;

  @HiveField(5)
  final Map<String, dynamic> data; // Flexible data storage

  @HiveField(6)
  final String? doctorName;

  @HiveField(7)
  final String? clinicName;

  @HiveField(8)
  final DateTime recordDate;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  final DateTime updatedAt;

  @HiveField(11)
  final List<String>? attachments; // File paths or URLs

  @HiveField(12)
  final String status; // 'active', 'completed', 'cancelled'

  const MedicalRecord({
    required this.id,
    required this.patientId,
    required this.type,
    required this.title,
    this.description,
    required this.data,
    this.doctorName,
    this.clinicName,
    required this.recordDate,
    required this.createdAt,
    required this.updatedAt,
    this.attachments,
    this.status = 'active',
  });

  MedicalRecord copyWith({
    String? id,
    String? patientId,
    String? type,
    String? title,
    String? description,
    Map<String, dynamic>? data,
    String? doctorName,
    String? clinicName,
    DateTime? recordDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? attachments,
    String? status,
  }) {
    return MedicalRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      data: data ?? this.data,
      doctorName: doctorName ?? this.doctorName,
      clinicName: clinicName ?? this.clinicName,
      recordDate: recordDate ?? this.recordDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'type': type,
      'title': title,
      'description': description,
      'data': data,
      'doctorName': doctorName,
      'clinicName': clinicName,
      'recordDate': recordDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'attachments': attachments,
      'status': status,
    };
  }

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      data: Map<String, dynamic>.from(json['data'] as Map),
      doctorName: json['doctorName'] as String?,
      clinicName: json['clinicName'] as String?,
      recordDate: DateTime.parse(json['recordDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      attachments: (json['attachments'] as List<dynamic>?)?.cast<String>(),
      status: json['status'] as String? ?? 'active',
    );
  }

  // Helper methods for specific record types
  static MedicalRecord createVitalSigns({
    required String id,
    required String patientId,
    required double bloodPressureSystolic,
    required double bloodPressureDiastolic,
    required double heartRate,
    required double temperature,
    required double weight,
    required double height,
    String? doctorName,
    String? clinicName,
    DateTime? recordDate,
  }) {
    final now = DateTime.now();
    return MedicalRecord(
      id: id,
      patientId: patientId,
      type: 'vital_signs',
      title: 'Vital Signs',
      data: {
        'bloodPressureSystolic': bloodPressureSystolic,
        'bloodPressureDiastolic': bloodPressureDiastolic,
        'heartRate': heartRate,
        'temperature': temperature,
        'weight': weight,
        'height': height,
        'bmi': weight / ((height / 100) * (height / 100)),
      },
      doctorName: doctorName,
      clinicName: clinicName,
      recordDate: recordDate ?? now,
      createdAt: now,
      updatedAt: now,
    );
  }

  static MedicalRecord createAppointment({
    required String id,
    required String patientId,
    required String doctorName,
    required String clinicName,
    required DateTime appointmentDate,
    required String reason,
    String? notes,
    String status = 'scheduled',
  }) {
    final now = DateTime.now();
    return MedicalRecord(
      id: id,
      patientId: patientId,
      type: 'appointment',
      title: 'Appointment with $doctorName',
      description: reason,
      data: {
        'reason': reason,
        'notes': notes,
        'appointmentDate': appointmentDate.toIso8601String(),
      },
      doctorName: doctorName,
      clinicName: clinicName,
      recordDate: appointmentDate,
      createdAt: now,
      updatedAt: now,
      status: status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        patientId,
        type,
        title,
        description,
        data,
        doctorName,
        clinicName,
        recordDate,
        createdAt,
        updatedAt,
        attachments,
        status,
      ];
}
