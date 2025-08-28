import 'package:equatable/equatable.dart';
import '../../models/fhir_observation.dart';

/// Base class for Observation BLoC events
abstract class ObservationEvent extends Equatable {
  const ObservationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load observations for a specific patient
class LoadObservationsForPatient extends ObservationEvent {
  final String patientId;
  final bool forceRefresh;

  const LoadObservationsForPatient({
    required this.patientId,
    this.forceRefresh = false,
  });

  @override
  List<Object?> get props => [patientId, forceRefresh];
}

/// Event to load a specific observation by ID
class LoadObservationById extends ObservationEvent {
  final String observationId;

  const LoadObservationById(this.observationId);

  @override
  List<Object?> get props => [observationId];
}

/// Event to create a new observation
class CreateObservation extends ObservationEvent {
  final FhirObservation observation;

  const CreateObservation(this.observation);

  @override
  List<Object?> get props => [observation];
}

/// Event to update an existing observation
class UpdateObservation extends ObservationEvent {
  final FhirObservation observation;

  const UpdateObservation(this.observation);

  @override
  List<Object?> get props => [observation];
}

/// Event to delete an observation
class DeleteObservation extends ObservationEvent {
  final String observationId;

  const DeleteObservation(this.observationId);

  @override
  List<Object?> get props => [observationId];
}

/// Event to delete all observations for a patient
class DeleteObservationsForPatient extends ObservationEvent {
  final String patientId;

  const DeleteObservationsForPatient(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to load recent observations for a patient
class LoadRecentObservationsForPatient extends ObservationEvent {
  final String patientId;
  final int limit;

  const LoadRecentObservationsForPatient({
    required this.patientId,
    this.limit = 10,
  });

  @override
  List<Object?> get props => [patientId, limit];
}

/// Event to filter observations by status
class FilterObservationsByStatus extends ObservationEvent {
  final String status;

  const FilterObservationsByStatus(this.status);

  @override
  List<Object?> get props => [status];
}

/// Event to filter observations by category
class FilterObservationsByCategory extends ObservationEvent {
  final String category;

  const FilterObservationsByCategory(this.category);

  @override
  List<Object?> get props => [category];
}

/// Event to filter observations by date range
class FilterObservationsByDateRange extends ObservationEvent {
  final DateTime? startDate;
  final DateTime? endDate;

  const FilterObservationsByDateRange({
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

/// Event to search observations
class SearchObservations extends ObservationEvent {
  final String query;

  const SearchObservations(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event to sync observations with server
class SyncObservations extends ObservationEvent {
  final String patientId;

  const SyncObservations(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to clear all local observation data
class ClearObservations extends ObservationEvent {
  const ClearObservations();
}

/// Event to refresh observation data
class RefreshObservations extends ObservationEvent {
  final String patientId;

  const RefreshObservations(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to load observation statistics
class LoadObservationStats extends ObservationEvent {
  const LoadObservationStats();
}

/// Event to reset observation state
class ResetObservationState extends ObservationEvent {
  const ResetObservationState();
}

/// Event to select an observation
class SelectObservation extends ObservationEvent {
  final FhirObservation? observation;

  const SelectObservation(this.observation);

  @override
  List<Object?> get props => [observation];
}

/// Event to load observations by patient with pagination
class LoadObservationsForPatientPaginated extends ObservationEvent {
  final String patientId;
  final int page;
  final int pageSize;

  const LoadObservationsForPatientPaginated({
    required this.patientId,
    required this.page,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [patientId, page, pageSize];
}

/// Event to check connectivity status
class CheckObservationConnectivity extends ObservationEvent {
  const CheckObservationConnectivity();
}

/// Event to load observations count for patient
class LoadObservationsCountForPatient extends ObservationEvent {
  final String patientId;

  const LoadObservationsCountForPatient(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

/// Event to export observation data
class ExportObservationData extends ObservationEvent {
  const ExportObservationData();
}

/// Event to import observation data
class ImportObservationData extends ObservationEvent {
  final Map<String, dynamic> data;

  const ImportObservationData(this.data);

  @override
  List<Object?> get props => [data];
}
