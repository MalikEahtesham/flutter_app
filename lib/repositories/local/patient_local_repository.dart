import 'package:hive/hive.dart';
import '../../models/fhir_patient.dart';
import '../../services/hive_service.dart';

/// Local repository for Patient data using Hive
class PatientLocalRepository {
  Box<FhirPatient> get _box => HiveService.patientsBox;

  /// Get all patients from local storage
  Future<List<FhirPatient>> getAllPatients() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw Exception('Failed to get patients from local storage: $e');
    }
  }

  /// Get patient by ID from local storage
  Future<FhirPatient?> getPatientById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw Exception('Failed to get patient by ID from local storage: $e');
    }
  }

  /// Save patient to local storage
  Future<void> savePatient(FhirPatient patient) async {
    try {
      final updatedPatient = patient.copyWith(
        lastUpdated: DateTime.now(),
      );
      await _box.put(patient.id, updatedPatient);
    } catch (e) {
      throw Exception('Failed to save patient to local storage: $e');
    }
  }

  /// Save multiple patients to local storage
  Future<void> savePatients(List<FhirPatient> patients) async {
    try {
      final Map<String, FhirPatient> patientsMap = {};
      for (final patient in patients) {
        final updatedPatient = patient.copyWith(
          lastUpdated: DateTime.now(),
        );
        patientsMap[patient.id] = updatedPatient;
      }
      await _box.putAll(patientsMap);
    } catch (e) {
      throw Exception('Failed to save patients to local storage: $e');
    }
  }

  /// Update patient in local storage
  Future<void> updatePatient(FhirPatient patient) async {
    try {
      if (!_box.containsKey(patient.id)) {
        throw Exception('Patient with ID ${patient.id} not found in local storage');
      }
      
      final updatedPatient = patient.copyWith(
        lastUpdated: DateTime.now(),
      );
      await _box.put(patient.id, updatedPatient);
    } catch (e) {
      throw Exception('Failed to update patient in local storage: $e');
    }
  }

  /// Delete patient from local storage
  Future<void> deletePatient(String id) async {
    try {
      if (!_box.containsKey(id)) {
        throw Exception('Patient with ID $id not found in local storage');
      }
      await _box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete patient from local storage: $e');
    }
  }

  /// Check if patient exists in local storage
  Future<bool> patientExists(String id) async {
    try {
      return _box.containsKey(id);
    } catch (e) {
      throw Exception('Failed to check if patient exists in local storage: $e');
    }
  }

  /// Search patients by name
  Future<List<FhirPatient>> searchPatientsByName(String query) async {
    try {
      if (query.isEmpty) return getAllPatients();
      
      final allPatients = _box.values.toList();
      final lowerQuery = query.toLowerCase();
      
      return allPatients.where((patient) {
        final displayName = patient.displayName.toLowerCase();
        return displayName.contains(lowerQuery);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search patients by name: $e');
    }
  }

  /// Get patients by gender
  Future<List<FhirPatient>> getPatientsByGender(String gender) async {
    try {
      final allPatients = _box.values.toList();
      return allPatients.where((patient) => 
        patient.gender?.toLowerCase() == gender.toLowerCase()
      ).toList();
    } catch (e) {
      throw Exception('Failed to get patients by gender: $e');
    }
  }

  /// Get active patients only
  Future<List<FhirPatient>> getActivePatients() async {
    try {
      final allPatients = _box.values.toList();
      return allPatients.where((patient) => patient.active == true).toList();
    } catch (e) {
      throw Exception('Failed to get active patients: $e');
    }
  }

  /// Get patients count
  Future<int> getPatientsCount() async {
    try {
      return _box.length;
    } catch (e) {
      throw Exception('Failed to get patients count: $e');
    }
  }

  /// Clear all patients from local storage
  Future<void> clearAllPatients() async {
    try {
      await _box.clear();
    } catch (e) {
      throw Exception('Failed to clear all patients from local storage: $e');
    }
  }

  /// Get patients modified after a specific date
  Future<List<FhirPatient>> getPatientsModifiedAfter(DateTime date) async {
    try {
      final allPatients = _box.values.toList();
      return allPatients.where((patient) {
        return patient.lastUpdated != null && 
               patient.lastUpdated!.isAfter(date);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get patients modified after date: $e');
    }
  }

  /// Get patients with pagination
  Future<List<FhirPatient>> getPatientsPaginated({
    int page = 0,
    int pageSize = 20,
  }) async {
    try {
      final allPatients = _box.values.toList();
      final startIndex = page * pageSize;
      final endIndex = (startIndex + pageSize).clamp(0, allPatients.length);
      
      if (startIndex >= allPatients.length) {
        return [];
      }
      
      return allPatients.sublist(startIndex, endIndex);
    } catch (e) {
      throw Exception('Failed to get patients with pagination: $e');
    }
  }

  /// Get patient statistics
  Future<Map<String, dynamic>> getPatientStats() async {
    try {
      final allPatients = _box.values.toList();
      final activeCount = allPatients.where((p) => p.active == true).length;
      final inactiveCount = allPatients.length - activeCount;
      
      final genderStats = <String, int>{};
      for (final patient in allPatients) {
        final gender = patient.gender ?? 'unknown';
        genderStats[gender] = (genderStats[gender] ?? 0) + 1;
      }
      
      return {
        'total': allPatients.length,
        'active': activeCount,
        'inactive': inactiveCount,
        'by_gender': genderStats,
        'last_updated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Failed to get patient statistics: $e');
    }
  }
}
