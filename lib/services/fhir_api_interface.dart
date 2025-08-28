import '../models/fhir_patient.dart';
import '../models/fhir_observation.dart';

/// Abstract interface for FHIR API services
abstract class FhirApiInterface {
  /// Get all patients from FHIR server
  Future<List<FhirPatient>> getPatients({
    int? count,
    String? searchParams,
  });

  /// Get patient by ID from FHIR server
  Future<FhirPatient?> getPatientById(String id);

  /// Create new patient on FHIR server
  Future<FhirPatient> createPatient(FhirPatient patient);

  /// Update patient on FHIR server
  Future<FhirPatient> updatePatient(FhirPatient patient);

  /// Delete patient from FHIR server
  Future<void> deletePatient(String id);

  /// Get observations for a patient from FHIR server
  Future<List<FhirObservation>> getObservationsForPatient(
    String patientId, {
    int? count,
    String? category,
  });

  /// Get observation by ID from FHIR server
  Future<FhirObservation?> getObservationById(String id);

  /// Create new observation on FHIR server
  Future<FhirObservation> createObservation(FhirObservation observation);

  /// Update observation on FHIR server
  Future<FhirObservation> updateObservation(FhirObservation observation);

  /// Delete observation from FHIR server
  Future<void> deleteObservation(String id);

  /// Check server connectivity
  Future<bool> checkConnectivity();

  /// Dispose resources
  void dispose();
}
