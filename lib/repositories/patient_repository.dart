import 'dart:io';
import '../models/fhir_patient.dart';
import '../services/fhir_api_interface.dart';
import 'local/patient_local_repository.dart';

/// Repository for Patient data with offline-first behavior
class PatientRepository {
  final FhirApiInterface _apiService;
  final PatientLocalRepository _localRepository;

  PatientRepository({
    required FhirApiInterface apiService,
    required PatientLocalRepository localRepository,
  })  : _apiService = apiService,
        _localRepository = localRepository;

  /// Get all patients with offline-first behavior
  Future<List<FhirPatient>> getAllPatients({
    bool forceRefresh = false,
  }) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected && forceRefresh) {
        // Fetch from API and update local storage
        try {
          final apiPatients = await _apiService.getPatients(count: 50);
          await _localRepository.savePatients(apiPatients);
          return apiPatients;
        } catch (e) {
          // If API fails, fall back to local data
          return await _localRepository.getAllPatients();
        }
      } else {
        // Return local data
        final localPatients = await _localRepository.getAllPatients();
        
        // If no local data and we have connectivity, try to fetch from API
        if (localPatients.isEmpty && isConnected) {
          try {
            final apiPatients = await _apiService.getPatients(count: 50);
            await _localRepository.savePatients(apiPatients);
            return apiPatients;
          } catch (e) {
            return localPatients;
          }
        }
        
        return localPatients;
      }
    } catch (e) {
      // Always fall back to local data on error
      return await _localRepository.getAllPatients();
    }
  }

  /// Get patient by ID with offline-first behavior
  Future<FhirPatient?> getPatientById(String id) async {
    try {
      // First check local storage
      final localPatient = await _localRepository.getPatientById(id);
      
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected) {
        try {
          // Try to get latest from API
          final apiPatient = await _apiService.getPatientById(id);
          if (apiPatient != null) {
            // Update local storage with latest data
            await _localRepository.savePatient(apiPatient);
            return apiPatient;
          }
        } catch (e) {
          // If API fails, return local data
          return localPatient;
        }
      }
      
      return localPatient;
    } catch (e) {
      // Fall back to local data
      return await _localRepository.getPatientById(id);
    }
  }

  /// Create new patient
  Future<FhirPatient> createPatient(FhirPatient patient) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected) {
        try {
          // Create on server first
          final createdPatient = await _apiService.createPatient(patient);
          // Save to local storage
          await _localRepository.savePatient(createdPatient);
          return createdPatient;
        } catch (e) {
          // If API fails, save locally with temporary ID
          final localPatient = patient.copyWith(
            id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
            lastUpdated: DateTime.now(),
          );
          await _localRepository.savePatient(localPatient);
          return localPatient;
        }
      } else {
        // Save locally with temporary ID
        final localPatient = patient.copyWith(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          lastUpdated: DateTime.now(),
        );
        await _localRepository.savePatient(localPatient);
        return localPatient;
      }
    } catch (e) {
      throw Exception('Failed to create patient: $e');
    }
  }

  /// Update existing patient
  Future<FhirPatient> updatePatient(FhirPatient patient) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected && !patient.id.startsWith('temp_')) {
        try {
          // Update on server first
          final updatedPatient = await _apiService.updatePatient(patient);
          // Update local storage
          await _localRepository.updatePatient(updatedPatient);
          return updatedPatient;
        } catch (e) {
          // If API fails, update locally
          final localPatient = patient.copyWith(lastUpdated: DateTime.now());
          await _localRepository.updatePatient(localPatient);
          return localPatient;
        }
      } else {
        // Update locally
        final localPatient = patient.copyWith(lastUpdated: DateTime.now());
        await _localRepository.updatePatient(localPatient);
        return localPatient;
      }
    } catch (e) {
      throw Exception('Failed to update patient: $e');
    }
  }

  /// Delete patient
  Future<void> deletePatient(String id) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected && !id.startsWith('temp_')) {
        try {
          // Delete from server first
          await _apiService.deletePatient(id);
        } catch (e) {
          // Continue with local deletion even if API fails
        }
      }
      
      // Delete from local storage
      await _localRepository.deletePatient(id);
    } catch (e) {
      throw Exception('Failed to delete patient: $e');
    }
  }

  /// Search patients by name
  Future<List<FhirPatient>> searchPatientsByName(String query) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected) {
        try {
          // Search on server
          final apiPatients = await _apiService.getPatients(
            searchParams: 'name=$query',
            count: 20,
          );
          // Update local storage with search results
          await _localRepository.savePatients(apiPatients);
          return apiPatients;
        } catch (e) {
          // Fall back to local search
          return await _localRepository.searchPatientsByName(query);
        }
      } else {
        // Search locally
        return await _localRepository.searchPatientsByName(query);
      }
    } catch (e) {
      // Fall back to local search
      return await _localRepository.searchPatientsByName(query);
    }
  }

  /// Get patients by gender
  Future<List<FhirPatient>> getPatientsByGender(String gender) async {
    return await _localRepository.getPatientsByGender(gender);
  }

  /// Get active patients only
  Future<List<FhirPatient>> getActivePatients() async {
    return await _localRepository.getActivePatients();
  }

  /// Get patients count
  Future<int> getPatientsCount() async {
    return await _localRepository.getPatientsCount();
  }

  /// Sync local data with server
  Future<void> syncWithServer() async {
    try {
      final isConnected = await _apiService.checkConnectivity();
      if (!isConnected) {
        throw const SocketException('No internet connection');
      }

      // Get all local patients
      final localPatients = await _localRepository.getAllPatients();
      
      // Sync temporary patients (created offline)
      final tempPatients = localPatients.where((p) => p.id.startsWith('temp_')).toList();
      for (final tempPatient in tempPatients) {
        try {
          // Create on server
          final serverPatient = await _apiService.createPatient(tempPatient);
          // Remove temp patient and add server patient
          await _localRepository.deletePatient(tempPatient.id);
          await _localRepository.savePatient(serverPatient);
        } catch (e) {
          // Skip this patient and continue with others
          continue;
        }
      }

      // Fetch latest data from server
      final serverPatients = await _apiService.getPatients(count: 100);
      await _localRepository.savePatients(serverPatients);
      
    } catch (e) {
      throw Exception('Failed to sync with server: $e');
    }
  }

  /// Check if patient exists
  Future<bool> patientExists(String id) async {
    return await _localRepository.patientExists(id);
  }

  /// Get patient statistics
  Future<Map<String, dynamic>> getPatientStats() async {
    return await _localRepository.getPatientStats();
  }

  /// Get patients with pagination
  Future<List<FhirPatient>> getPatientsPaginated({
    int page = 0,
    int pageSize = 20,
  }) async {
    return await _localRepository.getPatientsPaginated(
      page: page,
      pageSize: pageSize,
    );
  }

  /// Clear all local data
  Future<void> clearLocalData() async {
    await _localRepository.clearAllPatients();
  }

  /// Check connectivity status
  Future<bool> isOnline() async {
    return await _apiService.checkConnectivity();
  }
}
