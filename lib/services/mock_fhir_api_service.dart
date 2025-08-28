import 'dart:io';
import 'dart:math';
import '../models/fhir_patient.dart';
import '../models/fhir_observation.dart';
import 'mock_data_service.dart';
import 'fhir_api_interface.dart';

/// Mock FHIR API Service for testing and demo purposes
/// This service simulates a real FHIR server with mock data
class MockFhirApiService implements FhirApiInterface {
  static const Duration _simulatedDelay = Duration(milliseconds: 500);
  final Random _random = Random();

  // In-memory storage for mock data
  final List<FhirPatient> _patients = [];
  final List<FhirObservation> _observations = [];

  MockFhirApiService() {
    _initializeMockData();
  }

  /// Initialize mock data
  void _initializeMockData() {
    _patients.addAll(MockDataService.generateSamplePatients());
    _observations.addAll(MockDataService.generateAllSampleObservations());
  }

  /// Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(_simulatedDelay);
  }

  /// Simulate network errors occasionally
  void _simulateNetworkError() {
    if (_random.nextDouble() < 0.05) {
      // 5% chance of error
      throw const SocketException('Simulated network error');
    }
  }

  /// Get all patients from mock server
  @override
  Future<List<FhirPatient>> getPatients({
    int? count,
    String? searchParams,
  }) async {
    await _simulateDelay();
    _simulateNetworkError();

    List<FhirPatient> result = List.from(_patients);

    // Handle search parameters
    if (searchParams != null) {
      final params = Uri.splitQueryString(searchParams);

      if (params.containsKey('name')) {
        final nameQuery = params['name']!.toLowerCase();
        result = result.where((patient) {
          return patient.displayName.toLowerCase().contains(nameQuery);
        }).toList();
      }

      if (params.containsKey('gender')) {
        final gender = params['gender']!.toLowerCase();
        result = result.where((patient) {
          return patient.gender?.toLowerCase() == gender;
        }).toList();
      }

      if (params.containsKey('active')) {
        final active = params['active']!.toLowerCase() == 'true';
        result = result.where((patient) {
          return patient.active == active;
        }).toList();
      }
    }

    // Apply count limit
    if (count != null && count > 0) {
      result = result.take(count).toList();
    }

    return result;
  }

  /// Get patient by ID from mock server
  @override
  Future<FhirPatient?> getPatientById(String id) async {
    await _simulateDelay();
    _simulateNetworkError();

    try {
      return _patients.firstWhere((patient) => patient.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Create new patient on mock server
  @override
  Future<FhirPatient> createPatient(FhirPatient patient) async {
    await _simulateDelay();
    _simulateNetworkError();

    // Generate new ID if not provided or if it's a temp ID
    String newId = patient.id;
    if (newId.startsWith('temp_') || _patients.any((p) => p.id == newId)) {
      newId = 'patient-${DateTime.now().millisecondsSinceEpoch}';
    }

    final createdPatient = patient.copyWith(
      id: newId,
      lastUpdated: DateTime.now(),
    );

    _patients.add(createdPatient);
    return createdPatient;
  }

  /// Update patient on mock server
  @override
  Future<FhirPatient> updatePatient(FhirPatient patient) async {
    await _simulateDelay();
    _simulateNetworkError();

    final index = _patients.indexWhere((p) => p.id == patient.id);
    if (index == -1) {
      throw HttpException('Patient not found: ${patient.id}');
    }

    final updatedPatient = patient.copyWith(lastUpdated: DateTime.now());

    _patients[index] = updatedPatient;
    return updatedPatient;
  }

  /// Delete patient from mock server
  @override
  Future<void> deletePatient(String id) async {
    await _simulateDelay();
    _simulateNetworkError();

    final index = _patients.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw HttpException('Patient not found: $id');
    }

    _patients.removeAt(index);

    // Also remove associated observations
    _observations.removeWhere(
      (obs) => obs.subject.contains(id) || obs.subject.endsWith('/$id'),
    );
  }

  /// Get observations for a patient from mock server
  @override
  Future<List<FhirObservation>> getObservationsForPatient(
    String patientId, {
    int? count,
    String? category,
  }) async {
    await _simulateDelay();
    _simulateNetworkError();

    List<FhirObservation> result = _observations.where((obs) {
      return obs.subject.contains(patientId) ||
          obs.subject.endsWith('/$patientId');
    }).toList();

    // Filter by category if specified
    if (category != null) {
      result = result.where((obs) {
        if (obs.category?.coding != null) {
          return obs.category!.coding!.any(
            (coding) =>
                coding.code?.toLowerCase() == category.toLowerCase() ||
                coding.display?.toLowerCase().contains(
                      category.toLowerCase(),
                    ) ==
                    true,
          );
        }
        return false;
      }).toList();
    }

    // Sort by effective date (most recent first)
    result.sort((a, b) {
      final dateA = a.effectiveDateTime ?? DateTime(1900);
      final dateB = b.effectiveDateTime ?? DateTime(1900);
      return dateB.compareTo(dateA);
    });

    // Apply count limit
    if (count != null && count > 0) {
      result = result.take(count).toList();
    }

    return result;
  }

  /// Get observation by ID from mock server
  @override
  Future<FhirObservation?> getObservationById(String id) async {
    await _simulateDelay();
    _simulateNetworkError();

    try {
      return _observations.firstWhere((obs) => obs.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Create new observation on mock server
  @override
  Future<FhirObservation> createObservation(FhirObservation observation) async {
    await _simulateDelay();
    _simulateNetworkError();

    // Generate new ID if not provided or if it's a temp ID
    String newId = observation.id;
    if (newId.startsWith('temp_') || _observations.any((o) => o.id == newId)) {
      newId = 'obs-${DateTime.now().millisecondsSinceEpoch}';
    }

    final createdObservation = observation.copyWith(
      id: newId,
      lastUpdated: DateTime.now(),
    );

    _observations.add(createdObservation);
    return createdObservation;
  }

  /// Update observation on mock server
  @override
  Future<FhirObservation> updateObservation(FhirObservation observation) async {
    await _simulateDelay();
    _simulateNetworkError();

    final index = _observations.indexWhere((o) => o.id == observation.id);
    if (index == -1) {
      throw HttpException('Observation not found: ${observation.id}');
    }

    final updatedObservation = observation.copyWith(
      lastUpdated: DateTime.now(),
    );

    _observations[index] = updatedObservation;
    return updatedObservation;
  }

  /// Delete observation from mock server
  @override
  Future<void> deleteObservation(String id) async {
    await _simulateDelay();
    _simulateNetworkError();

    final index = _observations.indexWhere((o) => o.id == id);
    if (index == -1) {
      throw HttpException('Observation not found: $id');
    }

    _observations.removeAt(index);
  }

  /// Check server connectivity (always returns true for mock)
  @override
  Future<bool> checkConnectivity() async {
    await Future.delayed(const Duration(milliseconds: 100));

    // Simulate occasional connectivity issues
    if (_random.nextDouble() < 0.02) {
      // 2% chance of connectivity issue
      return false;
    }

    return true;
  }

  /// Get server metadata (mock implementation)
  Future<Map<String, dynamic>> getMetadata() async {
    await _simulateDelay();

    return {
      'resourceType': 'CapabilityStatement',
      'id': 'mock-fhir-server',
      'status': 'active',
      'date': DateTime.now().toIso8601String(),
      'publisher': 'Mock FHIR Server',
      'kind': 'instance',
      'software': {'name': 'Mock FHIR API', 'version': '1.0.0'},
      'fhirVersion': '4.0.1',
      'format': ['application/fhir+json'],
      'rest': [
        {
          'mode': 'server',
          'resource': [
            {
              'type': 'Patient',
              'interaction': [
                {'code': 'read'},
                {'code': 'create'},
                {'code': 'update'},
                {'code': 'delete'},
                {'code': 'search-type'},
              ],
            },
            {
              'type': 'Observation',
              'interaction': [
                {'code': 'read'},
                {'code': 'create'},
                {'code': 'update'},
                {'code': 'delete'},
                {'code': 'search-type'},
              ],
            },
          ],
        },
      ],
    };
  }

  /// Reset mock data to initial state
  void resetMockData() {
    _patients.clear();
    _observations.clear();
    _initializeMockData();
  }

  /// Get current mock data statistics
  Map<String, int> getStats() {
    return {
      'patients': _patients.length,
      'observations': _observations.length,
      'active_patients': _patients.where((p) => p.active == true).length,
    };
  }

  /// Add sample data for testing
  void addSampleData() {
    final additionalPatients = [
      FhirPatient(
        id: 'patient-sample-${DateTime.now().millisecondsSinceEpoch}',
        name: [
          const PatientName(
            use: 'official',
            family: 'TestPatient',
            given: ['Sample'],
          ),
        ],
        gender: 'other',
        birthDate: '2000-01-01',
        active: true,
        lastUpdated: DateTime.now(),
      ),
    ];

    _patients.addAll(additionalPatients);

    // Add observations for the new patient
    for (final patient in additionalPatients) {
      _observations.addAll(
        MockDataService.generateSampleObservations(patient.id),
      );
    }
  }

  /// Dispose resources
  @override
  void dispose() {
    _patients.clear();
    _observations.clear();
  }
}
