import 'package:equatable/equatable.dart';
import '../../models/medical_record.dart';

/// Base class for Observation BLoC states
abstract class ObservationState extends Equatable {
  const ObservationState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ObservationInitial extends ObservationState {
  const ObservationInitial();
}

/// Loading state
class ObservationLoading extends ObservationState {
  final String? message;

  const ObservationLoading({this.message});

  @override
  List<Object?> get props => [message];
}

/// State when observations are successfully loaded
class ObservationsLoaded extends ObservationState {
  final List<MedicalRecord> observations;
  final String? patientId;
  final bool isOnline;
  final DateTime lastUpdated;
  final MedicalRecord? selectedObservation;
  final Map<String, dynamic>? stats;

  const ObservationsLoaded({
    required this.observations,
    this.patientId,
    required this.isOnline,
    required this.lastUpdated,
    this.selectedObservation,
    this.stats,
  });

  @override
  List<Object?> get props => [
        observations,
        patientId,
        isOnline,
        lastUpdated,
        selectedObservation,
        stats,
      ];

  /// Create a copy with updated properties
  ObservationsLoaded copyWith({
    List<MedicalRecord>? observations,
    String? patientId,
    bool? isOnline,
    DateTime? lastUpdated,
    MedicalRecord? selectedObservation,
    Map<String, dynamic>? stats,
    bool clearSelectedObservation = false,
  }) {
    return ObservationsLoaded(
      observations: observations ?? this.observations,
      patientId: patientId ?? this.patientId,
      isOnline: isOnline ?? this.isOnline,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      selectedObservation: clearSelectedObservation
          ? null
          : (selectedObservation ?? this.selectedObservation),
      stats: stats ?? this.stats,
    );
  }
}

/// State when a single observation is loaded
class ObservationLoaded extends ObservationState {
  final MedicalRecord observation;
  final bool isOnline;
  final DateTime lastUpdated;

  const ObservationLoaded({
    required this.observation,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [observation, isOnline, lastUpdated];
}

/// State when observation is successfully created
class ObservationCreated extends ObservationState {
  final MedicalRecord observation;
  final bool isOnline;

  const ObservationCreated({
    required this.observation,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [observation, isOnline];
}

/// State when observation is successfully updated
class ObservationUpdated extends ObservationState {
  final MedicalRecord observation;
  final bool isOnline;

  const ObservationUpdated({
    required this.observation,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [observation, isOnline];
}

/// State when observation is successfully deleted
class ObservationDeleted extends ObservationState {
  final String observationId;
  final bool isOnline;

  const ObservationDeleted({
    required this.observationId,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [observationId, isOnline];
}

/// State when observations are successfully searched
class ObservationsSearched extends ObservationState {
  final List<MedicalRecord> observations;
  final String query;
  final bool isOnline;
  final DateTime lastUpdated;

  const ObservationsSearched({
    required this.observations,
    required this.query,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [observations, query, isOnline, lastUpdated];
}

/// State when observations are successfully filtered
class ObservationsFiltered extends ObservationState {
  final List<MedicalRecord> observations;
  final String filterType;
  final String filterValue;
  final bool isOnline;
  final DateTime lastUpdated;

  const ObservationsFiltered({
    required this.observations,
    required this.filterType,
    required this.filterValue,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [observations, filterType, filterValue, isOnline, lastUpdated];
}

/// State when observations are filtered by date range
class ObservationsFilteredByDateRange extends ObservationState {
  final List<MedicalRecord> observations;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isOnline;
  final DateTime lastUpdated;

  const ObservationsFilteredByDateRange({
    required this.observations,
    this.startDate,
    this.endDate,
    required this.isOnline,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [observations, startDate, endDate, isOnline, lastUpdated];
}

/// State when sync is in progress
class ObservationSyncing extends ObservationState {
  final String message;
  final String patientId;

  const ObservationSyncing({
    required this.message,
    required this.patientId,
  });

  @override
  List<Object?> get props => [message, patientId];
}

/// State when sync is completed
class ObservationSynced extends ObservationState {
  final List<MedicalRecord> observations;
  final String patientId;
  final DateTime syncTime;
  final String message;

  const ObservationSynced({
    required this.observations,
    required this.patientId,
    required this.syncTime,
    required this.message,
  });

  @override
  List<Object?> get props => [observations, patientId, syncTime, message];
}

/// State when connectivity status is checked
class ObservationConnectivityChecked extends ObservationState {
  final bool isOnline;
  final DateTime checkedAt;

  const ObservationConnectivityChecked({
    required this.isOnline,
    required this.checkedAt,
  });

  @override
  List<Object?> get props => [isOnline, checkedAt];
}

/// State when observation statistics are loaded
class ObservationStatsLoaded extends ObservationState {
  final Map<String, dynamic> stats;
  final DateTime lastUpdated;

  const ObservationStatsLoaded({
    required this.stats,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [stats, lastUpdated];
}

/// State when observations count is loaded
class ObservationsCountLoaded extends ObservationState {
  final int count;
  final String patientId;
  final DateTime lastUpdated;

  const ObservationsCountLoaded({
    required this.count,
    required this.patientId,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [count, patientId, lastUpdated];
}

/// State when data is exported
class ObservationDataExported extends ObservationState {
  final Map<String, dynamic> exportData;
  final DateTime exportTime;

  const ObservationDataExported({
    required this.exportData,
    required this.exportTime,
  });

  @override
  List<Object?> get props => [exportData, exportTime];
}

/// State when data is imported
class ObservationDataImported extends ObservationState {
  final List<MedicalRecord> observations;
  final DateTime importTime;
  final String message;

  const ObservationDataImported({
    required this.observations,
    required this.importTime,
    required this.message,
  });

  @override
  List<Object?> get props => [observations, importTime, message];
}

/// Error state
class ObservationError extends ObservationState {
  final String message;
  final String? errorCode;
  final dynamic error;

  const ObservationError({
    required this.message,
    this.errorCode,
    this.error,
  });

  @override
  List<Object?> get props => [message, errorCode, error];
}

/// State when operation is successful with message
class ObservationOperationSuccess extends ObservationState {
  final String message;
  final DateTime timestamp;

  const ObservationOperationSuccess({
    required this.message,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [message, timestamp];
}
