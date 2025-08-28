import 'package:equatable/equatable.dart';
import '../../models/fhir_patient.dart';

/// Base class for Patient BLoC states
abstract class PatientState extends Equatable {
  const PatientState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class PatientInitial extends PatientState {
  const PatientInitial();
}

/// Loading state
class PatientLoading extends PatientState {
  final String? message;

  const PatientLoading({this.message});

  @override
  List<Object?> get props => [message];
}

/// State when patients are successfully loaded
class PatientsLoaded extends PatientState {
  final List<FhirPatient> patients;
  final bool isOnline;
  final DateTime lastUpdated;
  final FhirPatient? selectedPatient;
  final Map<String, dynamic>? stats;

  const PatientsLoaded({
    required this.patients,
    required this.isOnline,
    required this.lastUpdated,
    this.selectedPatient,
    this.stats,
  });

  @override
  List<Object?> get props => [
        patients,
        isOnline,
        lastUpdated,
        selectedPatient,
        stats,
      ];

  /// Create a copy with updated properties
  PatientsLoaded copyWith({
    List<FhirPatient>? patients,
    bool? isOnline,
    DateTime? lastUpdated,
    FhirPatient? selectedPatient,
    Map<String, dynamic>? stats,
    bool clearSelectedPatient = false,
  }) {
    return PatientsLoaded(
      patients: patients ?? this.patients,
      isOnline: isOnline ?? this.isOnline,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      selectedPatient: clearSelectedPatient ? null : (selectedPatient ?? this.selectedPatient),
      stats: stats ?? this.stats,
    );
  }
}

/// State when a single patient is loaded
class PatientLoaded extends PatientState {
  final FhirPatient patient;
  final bool isOnline;
  final DateTime lastUpdated;

  const PatientLoaded({
    required this.patient,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [patient, isOnline, lastUpdated];
}

/// State when patient is successfully created
class PatientCreated extends PatientState {
  final FhirPatient patient;
  final bool isOnline;

  const PatientCreated({
    required this.patient,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [patient, isOnline];
}

/// State when patient is successfully updated
class PatientUpdated extends PatientState {
  final FhirPatient patient;
  final bool isOnline;

  const PatientUpdated({
    required this.patient,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [patient, isOnline];
}

/// State when patient is successfully deleted
class PatientDeleted extends PatientState {
  final String patientId;
  final bool isOnline;

  const PatientDeleted({
    required this.patientId,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [patientId, isOnline];
}

/// State when patients are successfully searched
class PatientsSearched extends PatientState {
  final List<FhirPatient> patients;
  final String query;
  final bool isOnline;
  final DateTime lastUpdated;

  const PatientsSearched({
    required this.patients,
    required this.query,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [patients, query, isOnline, lastUpdated];
}

/// State when patients are successfully filtered
class PatientsFiltered extends PatientState {
  final List<FhirPatient> patients;
  final String filterType;
  final String filterValue;
  final bool isOnline;
  final DateTime lastUpdated;

  const PatientsFiltered({
    required this.patients,
    required this.filterType,
    required this.filterValue,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [patients, filterType, filterValue, isOnline, lastUpdated];
}

/// State when sync is in progress
class PatientSyncing extends PatientState {
  final String message;

  const PatientSyncing(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when sync is completed
class PatientSynced extends PatientState {
  final List<FhirPatient> patients;
  final DateTime syncTime;
  final String message;

  const PatientSynced({
    required this.patients,
    required this.syncTime,
    required this.message,
  });

  @override
  List<Object?> get props => [patients, syncTime, message];
}

/// State when connectivity status is checked
class ConnectivityChecked extends PatientState {
  final bool isOnline;
  final DateTime checkedAt;

  const ConnectivityChecked({
    required this.isOnline,
    required this.checkedAt,
  });

  @override
  List<Object?> get props => [isOnline, checkedAt];
}

/// State when patient statistics are loaded
class PatientStatsLoaded extends PatientState {
  final Map<String, dynamic> stats;
  final DateTime lastUpdated;

  const PatientStatsLoaded({
    required this.stats,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [stats, lastUpdated];
}

/// State when data is exported
class PatientDataExported extends PatientState {
  final Map<String, dynamic> exportData;
  final DateTime exportTime;

  const PatientDataExported({
    required this.exportData,
    required this.exportTime,
  });

  @override
  List<Object?> get props => [exportData, exportTime];
}

/// State when data is imported
class PatientDataImported extends PatientState {
  final List<FhirPatient> patients;
  final DateTime importTime;
  final String message;

  const PatientDataImported({
    required this.patients,
    required this.importTime,
    required this.message,
  });

  @override
  List<Object?> get props => [patients, importTime, message];
}

/// Error state
class PatientError extends PatientState {
  final String message;
  final String? errorCode;
  final dynamic error;

  const PatientError({
    required this.message,
    this.errorCode,
    this.error,
  });

  @override
  List<Object?> get props => [message, errorCode, error];
}

/// State when operation is successful with message
class PatientOperationSuccess extends PatientState {
  final String message;
  final DateTime timestamp;

  const PatientOperationSuccess({
    required this.message,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [message, timestamp];
}
