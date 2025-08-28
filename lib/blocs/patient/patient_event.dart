import 'package:equatable/equatable.dart';
import '../../models/fhir_patient.dart';

/// Base class for Patient BLoC events
abstract class PatientEvent extends Equatable {
  const PatientEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all patients
class LoadPatients extends PatientEvent {
  final bool forceRefresh;

  const LoadPatients({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Event to load a specific patient by ID
class LoadPatientById extends PatientEvent {
  final String patientId;

  const LoadPatientById(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to create a new patient
class CreatePatient extends PatientEvent {
  final FhirPatient patient;

  const CreatePatient(this.patient);

  @override
  List<Object?> get props => [patient];
}

/// Event to update an existing patient
class UpdatePatient extends PatientEvent {
  final FhirPatient patient;

  const UpdatePatient(this.patient);

  @override
  List<Object?> get props => [patient];
}

/// Event to delete a patient
class DeletePatient extends PatientEvent {
  final String patientId;

  const DeletePatient(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to search patients by name
class SearchPatients extends PatientEvent {
  final String query;

  const SearchPatients(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event to filter patients by gender
class FilterPatientsByGender extends PatientEvent {
  final String gender;

  const FilterPatientsByGender(this.gender);

  @override
  List<Object?> get props => [gender];
}

/// Event to load active patients only
class LoadActivePatients extends PatientEvent {
  const LoadActivePatients();
}

/// Event to sync local data with server
class SyncPatients extends PatientEvent {
  const SyncPatients();
}

/// Event to clear all local patient data
class ClearPatients extends PatientEvent {
  const ClearPatients();
}

/// Event to load patients with pagination
class LoadPatientsPaginated extends PatientEvent {
  final int page;
  final int pageSize;

  const LoadPatientsPaginated({
    required this.page,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [page, pageSize];
}

/// Event to refresh patient data
class RefreshPatients extends PatientEvent {
  const RefreshPatients();
}

/// Event to check connectivity status
class CheckConnectivity extends PatientEvent {
  const CheckConnectivity();
}

/// Event to load patient statistics
class LoadPatientStats extends PatientEvent {
  const LoadPatientStats();
}

/// Event to reset patient state
class ResetPatientState extends PatientEvent {
  const ResetPatientState();
}

/// Event to select a patient
class SelectPatient extends PatientEvent {
  final FhirPatient? patient;

  const SelectPatient(this.patient);

  @override
  List<Object?> get props => [patient];
}

/// Event to toggle patient active status
class TogglePatientActiveStatus extends PatientEvent {
  final String patientId;

  const TogglePatientActiveStatus(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to export patient data
class ExportPatientData extends PatientEvent {
  const ExportPatientData();
}

/// Event to import patient data
class ImportPatientData extends PatientEvent {
  final Map<String, dynamic> data;

  const ImportPatientData(this.data);

  @override
  List<Object?> get props => [data];
}
