import 'dart:io';
import '../models/fhir_observation.dart';
import '../services/fhir_api_interface.dart';
import 'local/observation_local_repository.dart';

/// Repository for Observation data with offline-first behavior
class ObservationRepository {
  final FhirApiInterface _apiService;
  final ObservationLocalRepository _localRepository;

  ObservationRepository({
    required FhirApiInterface apiService,
    required ObservationLocalRepository localRepository,
  })  : _apiService = apiService,
        _localRepository = localRepository;

  /// Get observations for a patient with offline-first behavior
  Future<List<FhirObservation>> getObservationsForPatient(
    String patientId, {
    bool forceRefresh = false,
  }) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected && forceRefresh) {
        // Fetch from API and update local storage
        try {
          final apiObservations = await _apiService.getObservationsForPatient(
            patientId,
            count: 50,
          );
          await _localRepository.saveObservations(apiObservations);
          return apiObservations;
        } catch (e) {
          // If API fails, fall back to local data
          return await _localRepository.getObservationsForPatient(patientId);
        }
      } else {
        // Return local data
        final localObservations = await _localRepository.getObservationsForPatient(patientId);
        
        // If no local data and we have connectivity, try to fetch from API
        if (localObservations.isEmpty && isConnected) {
          try {
            final apiObservations = await _apiService.getObservationsForPatient(
              patientId,
              count: 50,
            );
            await _localRepository.saveObservations(apiObservations);
            return apiObservations;
          } catch (e) {
            return localObservations;
          }
        }
        
        return localObservations;
      }
    } catch (e) {
      // Always fall back to local data on error
      return await _localRepository.getObservationsForPatient(patientId);
    }
  }

  /// Get observation by ID with offline-first behavior
  Future<FhirObservation?> getObservationById(String id) async {
    try {
      // First check local storage
      final localObservation = await _localRepository.getObservationById(id);
      
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected) {
        try {
          // Try to get latest from API
          final apiObservation = await _apiService.getObservationById(id);
          if (apiObservation != null) {
            // Update local storage with latest data
            await _localRepository.saveObservation(apiObservation);
            return apiObservation;
          }
        } catch (e) {
          // If API fails, return local data
          return localObservation;
        }
      }
      
      return localObservation;
    } catch (e) {
      // Fall back to local data
      return await _localRepository.getObservationById(id);
    }
  }

  /// Create new observation
  Future<FhirObservation> createObservation(FhirObservation observation) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected) {
        try {
          // Create on server first
          final createdObservation = await _apiService.createObservation(observation);
          // Save to local storage
          await _localRepository.saveObservation(createdObservation);
          return createdObservation;
        } catch (e) {
          // If API fails, save locally with temporary ID
          final localObservation = observation.copyWith(
            id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
            lastUpdated: DateTime.now(),
          );
          await _localRepository.saveObservation(localObservation);
          return localObservation;
        }
      } else {
        // Save locally with temporary ID
        final localObservation = observation.copyWith(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          lastUpdated: DateTime.now(),
        );
        await _localRepository.saveObservation(localObservation);
        return localObservation;
      }
    } catch (e) {
      throw Exception('Failed to create observation: $e');
    }
  }

  /// Update existing observation
  Future<FhirObservation> updateObservation(FhirObservation observation) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected && !observation.id.startsWith('temp_')) {
        try {
          // Update on server first
          final updatedObservation = await _apiService.updateObservation(observation);
          // Update local storage
          await _localRepository.updateObservation(updatedObservation);
          return updatedObservation;
        } catch (e) {
          // If API fails, update locally
          final localObservation = observation.copyWith(lastUpdated: DateTime.now());
          await _localRepository.updateObservation(localObservation);
          return localObservation;
        }
      } else {
        // Update locally
        final localObservation = observation.copyWith(lastUpdated: DateTime.now());
        await _localRepository.updateObservation(localObservation);
        return localObservation;
      }
    } catch (e) {
      throw Exception('Failed to update observation: $e');
    }
  }

  /// Delete observation
  Future<void> deleteObservation(String id) async {
    try {
      // Check connectivity
      final isConnected = await _apiService.checkConnectivity();
      
      if (isConnected && !id.startsWith('temp_')) {
        try {
          // Delete from server first
          await _apiService.deleteObservation(id);
        } catch (e) {
          // Continue with local deletion even if API fails
        }
      }
      
      // Delete from local storage
      await _localRepository.deleteObservation(id);
    } catch (e) {
      throw Exception('Failed to delete observation: $e');
    }
  }

  /// Delete all observations for a patient
  Future<void> deleteObservationsForPatient(String patientId) async {
    await _localRepository.deleteObservationsForPatient(patientId);
  }

  /// Get recent observations for a patient
  Future<List<FhirObservation>> getRecentObservationsForPatient(
    String patientId, {
    int limit = 10,
  }) async {
    return await _localRepository.getRecentObservationsForPatient(
      patientId,
      limit: limit,
    );
  }

  /// Get observations by status
  Future<List<FhirObservation>> getObservationsByStatus(String status) async {
    return await _localRepository.getObservationsByStatus(status);
  }

  /// Get observations by category
  Future<List<FhirObservation>> getObservationsByCategory(String category) async {
    return await _localRepository.getObservationsByCategory(category);
  }

  /// Get observations within date range
  Future<List<FhirObservation>> getObservationsInDateRange({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await _localRepository.getObservationsInDateRange(
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Search observations
  Future<List<FhirObservation>> searchObservations(String query) async {
    return await _localRepository.searchObservations(query);
  }

  /// Get observations count
  Future<int> getObservationsCount() async {
    return await _localRepository.getObservationsCount();
  }

  /// Get observations count for patient
  Future<int> getObservationsCountForPatient(String patientId) async {
    return await _localRepository.getObservationsCountForPatient(patientId);
  }

  /// Sync local data with server
  Future<void> syncWithServer(String patientId) async {
    try {
      final isConnected = await _apiService.checkConnectivity();
      if (!isConnected) {
        throw const SocketException('No internet connection');
      }

      // Get all local observations for patient
      final localObservations = await _localRepository.getObservationsForPatient(patientId);
      
      // Sync temporary observations (created offline)
      final tempObservations = localObservations.where((o) => o.id.startsWith('temp_')).toList();
      for (final tempObservation in tempObservations) {
        try {
          // Create on server
          final serverObservation = await _apiService.createObservation(tempObservation);
          // Remove temp observation and add server observation
          await _localRepository.deleteObservation(tempObservation.id);
          await _localRepository.saveObservation(serverObservation);
        } catch (e) {
          // Skip this observation and continue with others
          continue;
        }
      }

      // Fetch latest data from server
      final serverObservations = await _apiService.getObservationsForPatient(
        patientId,
        count: 100,
      );
      await _localRepository.saveObservations(serverObservations);
      
    } catch (e) {
      throw Exception('Failed to sync observations with server: $e');
    }
  }

  /// Check if observation exists
  Future<bool> observationExists(String id) async {
    return await _localRepository.observationExists(id);
  }

  /// Get observation statistics
  Future<Map<String, dynamic>> getObservationStats() async {
    return await _localRepository.getObservationStats();
  }

  /// Clear all local data
  Future<void> clearLocalData() async {
    await _localRepository.clearAllObservations();
  }

  /// Get all observations from local storage
  Future<List<FhirObservation>> getAllObservations() async {
    return await _localRepository.getAllObservations();
  }

  /// Check connectivity status
  Future<bool> isOnline() async {
    return await _apiService.checkConnectivity();
  }
}
