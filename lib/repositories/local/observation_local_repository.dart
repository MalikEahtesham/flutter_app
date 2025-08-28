import 'package:hive/hive.dart';
import '../../models/fhir_observation.dart';
import '../../services/hive_service.dart';

/// Local repository for Observation data using Hive
class ObservationLocalRepository {
  Box<FhirObservation> get _box => HiveService.observationsBox;

  /// Get all observations from local storage
  Future<List<FhirObservation>> getAllObservations() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw Exception('Failed to get observations from local storage: $e');
    }
  }

  /// Get observation by ID from local storage
  Future<FhirObservation?> getObservationById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw Exception('Failed to get observation by ID from local storage: $e');
    }
  }

  /// Get observations for a specific patient
  Future<List<FhirObservation>> getObservationsForPatient(String patientId) async {
    try {
      final allObservations = _box.values.toList();
      return allObservations.where((observation) {
        // Extract patient ID from subject reference
        final subjectRef = observation.subject;
        return subjectRef.contains(patientId) || subjectRef.endsWith('/$patientId');
      }).toList();
    } catch (e) {
      throw Exception('Failed to get observations for patient: $e');
    }
  }

  /// Save observation to local storage
  Future<void> saveObservation(FhirObservation observation) async {
    try {
      final updatedObservation = observation.copyWith(
        lastUpdated: DateTime.now(),
      );
      await _box.put(observation.id, updatedObservation);
    } catch (e) {
      throw Exception('Failed to save observation to local storage: $e');
    }
  }

  /// Save multiple observations to local storage
  Future<void> saveObservations(List<FhirObservation> observations) async {
    try {
      final Map<String, FhirObservation> observationsMap = {};
      for (final observation in observations) {
        final updatedObservation = observation.copyWith(
          lastUpdated: DateTime.now(),
        );
        observationsMap[observation.id] = updatedObservation;
      }
      await _box.putAll(observationsMap);
    } catch (e) {
      throw Exception('Failed to save observations to local storage: $e');
    }
  }

  /// Update observation in local storage
  Future<void> updateObservation(FhirObservation observation) async {
    try {
      if (!_box.containsKey(observation.id)) {
        throw Exception('Observation with ID ${observation.id} not found in local storage');
      }
      
      final updatedObservation = observation.copyWith(
        lastUpdated: DateTime.now(),
      );
      await _box.put(observation.id, updatedObservation);
    } catch (e) {
      throw Exception('Failed to update observation in local storage: $e');
    }
  }

  /// Delete observation from local storage
  Future<void> deleteObservation(String id) async {
    try {
      if (!_box.containsKey(id)) {
        throw Exception('Observation with ID $id not found in local storage');
      }
      await _box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete observation from local storage: $e');
    }
  }

  /// Delete all observations for a patient
  Future<void> deleteObservationsForPatient(String patientId) async {
    try {
      final patientObservations = await getObservationsForPatient(patientId);
      for (final observation in patientObservations) {
        await _box.delete(observation.id);
      }
    } catch (e) {
      throw Exception('Failed to delete observations for patient: $e');
    }
  }

  /// Check if observation exists in local storage
  Future<bool> observationExists(String id) async {
    try {
      return _box.containsKey(id);
    } catch (e) {
      throw Exception('Failed to check if observation exists in local storage: $e');
    }
  }

  /// Get observations by status
  Future<List<FhirObservation>> getObservationsByStatus(String status) async {
    try {
      final allObservations = _box.values.toList();
      return allObservations.where((observation) => 
        observation.status.toLowerCase() == status.toLowerCase()
      ).toList();
    } catch (e) {
      throw Exception('Failed to get observations by status: $e');
    }
  }

  /// Get observations by category
  Future<List<FhirObservation>> getObservationsByCategory(String category) async {
    try {
      final allObservations = _box.values.toList();
      return allObservations.where((observation) {
        if (observation.category?.coding != null) {
          return observation.category!.coding!.any((coding) =>
            coding.code?.toLowerCase() == category.toLowerCase() ||
            coding.display?.toLowerCase().contains(category.toLowerCase()) == true
          );
        }
        return false;
      }).toList();
    } catch (e) {
      throw Exception('Failed to get observations by category: $e');
    }
  }

  /// Get observations within date range
  Future<List<FhirObservation>> getObservationsInDateRange({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final allObservations = _box.values.toList();
      return allObservations.where((observation) {
        final effectiveDate = observation.effectiveDateTime;
        if (effectiveDate == null) return false;
        
        if (startDate != null && effectiveDate.isBefore(startDate)) {
          return false;
        }
        if (endDate != null && effectiveDate.isAfter(endDate)) {
          return false;
        }
        return true;
      }).toList();
    } catch (e) {
      throw Exception('Failed to get observations in date range: $e');
    }
  }

  /// Get recent observations for a patient
  Future<List<FhirObservation>> getRecentObservationsForPatient(
    String patientId, {
    int limit = 10,
  }) async {
    try {
      final patientObservations = await getObservationsForPatient(patientId);
      
      // Sort by effective date (most recent first)
      patientObservations.sort((a, b) {
        final dateA = a.effectiveDateTime ?? DateTime(1900);
        final dateB = b.effectiveDateTime ?? DateTime(1900);
        return dateB.compareTo(dateA);
      });
      
      return patientObservations.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to get recent observations for patient: $e');
    }
  }

  /// Search observations by code or display name
  Future<List<FhirObservation>> searchObservations(String query) async {
    try {
      if (query.isEmpty) return getAllObservations();
      
      final allObservations = _box.values.toList();
      final lowerQuery = query.toLowerCase();
      
      return allObservations.where((observation) {
        final displayName = observation.displayName.toLowerCase();
        final codeText = observation.code.text?.toLowerCase() ?? '';
        
        return displayName.contains(lowerQuery) || 
               codeText.contains(lowerQuery);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search observations: $e');
    }
  }

  /// Get observations count
  Future<int> getObservationsCount() async {
    try {
      return _box.length;
    } catch (e) {
      throw Exception('Failed to get observations count: $e');
    }
  }

  /// Get observations count for patient
  Future<int> getObservationsCountForPatient(String patientId) async {
    try {
      final patientObservations = await getObservationsForPatient(patientId);
      return patientObservations.length;
    } catch (e) {
      throw Exception('Failed to get observations count for patient: $e');
    }
  }

  /// Clear all observations from local storage
  Future<void> clearAllObservations() async {
    try {
      await _box.clear();
    } catch (e) {
      throw Exception('Failed to clear all observations from local storage: $e');
    }
  }

  /// Get observations modified after a specific date
  Future<List<FhirObservation>> getObservationsModifiedAfter(DateTime date) async {
    try {
      final allObservations = _box.values.toList();
      return allObservations.where((observation) {
        return observation.lastUpdated != null && 
               observation.lastUpdated!.isAfter(date);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get observations modified after date: $e');
    }
  }

  /// Get observation statistics
  Future<Map<String, dynamic>> getObservationStats() async {
    try {
      final allObservations = _box.values.toList();
      
      final statusStats = <String, int>{};
      final categoryStats = <String, int>{};
      
      for (final observation in allObservations) {
        // Status statistics
        final status = observation.status;
        statusStats[status] = (statusStats[status] ?? 0) + 1;
        
        // Category statistics
        if (observation.category?.coding != null) {
          for (final coding in observation.category!.coding!) {
            final category = coding.display ?? coding.code ?? 'unknown';
            categoryStats[category] = (categoryStats[category] ?? 0) + 1;
          }
        }
      }
      
      return {
        'total': allObservations.length,
        'by_status': statusStats,
        'by_category': categoryStats,
        'last_updated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Failed to get observation statistics: $e');
    }
  }
}
