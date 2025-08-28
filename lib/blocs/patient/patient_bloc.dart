import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/patient_repository.dart';
import '../../services/hive_service.dart';
import 'patient_event.dart';
import 'patient_state.dart';

/// BLoC for managing Patient state and business logic
class PatientBloc extends Bloc<PatientEvent, PatientState> {
  final PatientRepository _repository;

  PatientBloc({required PatientRepository repository})
      : _repository = repository,
        super(const PatientInitial()) {
    // Register event handlers
    on<LoadPatients>(_onLoadPatients);
    on<LoadPatientById>(_onLoadPatientById);
    on<CreatePatient>(_onCreatePatient);
    on<UpdatePatient>(_onUpdatePatient);
    on<DeletePatient>(_onDeletePatient);
    on<SearchPatients>(_onSearchPatients);
    on<FilterPatientsByGender>(_onFilterPatientsByGender);
    on<LoadActivePatients>(_onLoadActivePatients);
    on<SyncPatients>(_onSyncPatients);
    on<ClearPatients>(_onClearPatients);
    on<LoadPatientsPaginated>(_onLoadPatientsPaginated);
    on<RefreshPatients>(_onRefreshPatients);
    on<CheckConnectivity>(_onCheckConnectivity);
    on<LoadPatientStats>(_onLoadPatientStats);
    on<ResetPatientState>(_onResetPatientState);
    on<SelectPatient>(_onSelectPatient);
    on<TogglePatientActiveStatus>(_onTogglePatientActiveStatus);
    on<ExportPatientData>(_onExportPatientData);
    on<ImportPatientData>(_onImportPatientData);
  }

  /// Handle loading all patients
  Future<void> _onLoadPatients(
    LoadPatients event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Loading patients...'));

      final patients = await _repository.getAllPatients(
        forceRefresh: event.forceRefresh,
      );
      final isOnline = await _repository.isOnline();

      emit(PatientsLoaded(
        patients: patients,
        isOnline: isOnline,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to load patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle loading a specific patient
  Future<void> _onLoadPatientById(
    LoadPatientById event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Loading patient...'));

      final patient = await _repository.getPatientById(event.patientId);
      if (patient != null) {
        final isOnline = await _repository.isOnline();
        emit(PatientLoaded(
          patient: patient,
          isOnline: isOnline,
          lastUpdated: DateTime.now(),
        ));
      } else {
        emit(const PatientError(
          message: 'Patient not found',
          errorCode: 'PATIENT_NOT_FOUND',
        ));
      }
    } catch (e) {
      emit(PatientError(
        message: 'Failed to load patient: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle creating a new patient
  Future<void> _onCreatePatient(
    CreatePatient event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Creating patient...'));

      final createdPatient = await _repository.createPatient(event.patient);
      final isOnline = await _repository.isOnline();

      emit(PatientCreated(
        patient: createdPatient,
        isOnline: isOnline,
      ));

      // Reload patients to update the list
      add(const LoadPatients());
    } catch (e) {
      emit(PatientError(
        message: 'Failed to create patient: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle updating a patient
  Future<void> _onUpdatePatient(
    UpdatePatient event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Updating patient...'));

      final updatedPatient = await _repository.updatePatient(event.patient);
      final isOnline = await _repository.isOnline();

      emit(PatientUpdated(
        patient: updatedPatient,
        isOnline: isOnline,
      ));

      // Reload patients to update the list
      add(const LoadPatients());
    } catch (e) {
      emit(PatientError(
        message: 'Failed to update patient: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle deleting a patient
  Future<void> _onDeletePatient(
    DeletePatient event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Deleting patient...'));

      await _repository.deletePatient(event.patientId);
      final isOnline = await _repository.isOnline();

      emit(PatientDeleted(
        patientId: event.patientId,
        isOnline: isOnline,
      ));

      // Reload patients to update the list
      add(const LoadPatients());
    } catch (e) {
      emit(PatientError(
        message: 'Failed to delete patient: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle searching patients
  Future<void> _onSearchPatients(
    SearchPatients event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Searching patients...'));

      final patients = await _repository.searchPatientsByName(event.query);
      final isOnline = await _repository.isOnline();

      emit(PatientsSearched(
        patients: patients,
        query: event.query,
        isOnline: isOnline,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to search patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle filtering patients by gender
  Future<void> _onFilterPatientsByGender(
    FilterPatientsByGender event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Filtering patients...'));

      final patients = await _repository.getPatientsByGender(event.gender);
      final isOnline = await _repository.isOnline();

      emit(PatientsFiltered(
        patients: patients,
        filterType: 'gender',
        filterValue: event.gender,
        isOnline: isOnline,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to filter patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle loading active patients
  Future<void> _onLoadActivePatients(
    LoadActivePatients event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Loading active patients...'));

      final patients = await _repository.getActivePatients();
      final isOnline = await _repository.isOnline();

      emit(PatientsFiltered(
        patients: patients,
        filterType: 'active',
        filterValue: 'true',
        isOnline: isOnline,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to load active patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle syncing patients with server
  Future<void> _onSyncPatients(
    SyncPatients event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientSyncing('Syncing with server...'));

      await _repository.syncWithServer();
      final patients = await _repository.getAllPatients();

      emit(PatientSynced(
        patients: patients,
        syncTime: DateTime.now(),
        message: 'Sync completed successfully',
      ));
    } on SocketException {
      emit(const PatientError(
        message: 'No internet connection available for sync',
        errorCode: 'NO_INTERNET',
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to sync patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle clearing all patients
  Future<void> _onClearPatients(
    ClearPatients event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Clearing patients...'));

      await _repository.clearLocalData();

      emit(PatientOperationSuccess(
        message: 'All patient data cleared',
        timestamp: DateTime.now(),
      ));

      // Reset to initial state
      add(const ResetPatientState());
    } catch (e) {
      emit(PatientError(
        message: 'Failed to clear patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle loading patients with pagination
  Future<void> _onLoadPatientsPaginated(
    LoadPatientsPaginated event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Loading patients...'));

      final patients = await _repository.getPatientsPaginated(
        page: event.page,
        pageSize: event.pageSize,
      );
      final isOnline = await _repository.isOnline();

      emit(PatientsLoaded(
        patients: patients,
        isOnline: isOnline,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to load patients: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle refreshing patients
  Future<void> _onRefreshPatients(
    RefreshPatients event,
    Emitter<PatientState> emit,
  ) async {
    add(const LoadPatients(forceRefresh: true));
  }

  /// Handle checking connectivity
  Future<void> _onCheckConnectivity(
    CheckConnectivity event,
    Emitter<PatientState> emit,
  ) async {
    try {
      final isOnline = await _repository.isOnline();
      emit(ConnectivityChecked(
        isOnline: isOnline,
        checkedAt: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to check connectivity: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle loading patient statistics
  Future<void> _onLoadPatientStats(
    LoadPatientStats event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Loading statistics...'));

      final stats = await _repository.getPatientStats();

      emit(PatientStatsLoaded(
        stats: stats,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to load statistics: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle resetting patient state
  Future<void> _onResetPatientState(
    ResetPatientState event,
    Emitter<PatientState> emit,
  ) async {
    emit(const PatientInitial());
  }

  /// Handle selecting a patient
  Future<void> _onSelectPatient(
    SelectPatient event,
    Emitter<PatientState> emit,
  ) async {
    if (state is PatientsLoaded) {
      final currentState = state as PatientsLoaded;
      emit(currentState.copyWith(selectedPatient: event.patient));
    }
  }

  /// Handle toggling patient active status
  Future<void> _onTogglePatientActiveStatus(
    TogglePatientActiveStatus event,
    Emitter<PatientState> emit,
  ) async {
    try {
      final patient = await _repository.getPatientById(event.patientId);
      if (patient != null) {
        final updatedPatient = patient.copyWith(active: !(patient.active ?? true));
        add(UpdatePatient(updatedPatient));
      }
    } catch (e) {
      emit(PatientError(
        message: 'Failed to toggle patient status: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle exporting patient data
  Future<void> _onExportPatientData(
    ExportPatientData event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Exporting data...'));

      final exportData = HiveService.exportData();

      emit(PatientDataExported(
        exportData: exportData,
        exportTime: DateTime.now(),
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to export data: ${e.toString()}',
        error: e,
      ));
    }
  }

  /// Handle importing patient data
  Future<void> _onImportPatientData(
    ImportPatientData event,
    Emitter<PatientState> emit,
  ) async {
    try {
      emit(const PatientLoading(message: 'Importing data...'));

      await HiveService.importData(event.data);
      final patients = await _repository.getAllPatients();

      emit(PatientDataImported(
        patients: patients,
        importTime: DateTime.now(),
        message: 'Data imported successfully',
      ));
    } catch (e) {
      emit(PatientError(
        message: 'Failed to import data: ${e.toString()}',
        error: e,
      ));
    }
  }
}
