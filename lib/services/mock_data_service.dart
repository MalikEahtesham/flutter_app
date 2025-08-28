// ignore_for_file: unnecessary_brace_in_string_interps

import '../models/fhir_patient.dart';
import '../models/fhir_observation.dart';

/// Service for generating mock FHIR data for testing and demo purposes
class MockDataService {
  /// Generate sample patients
  static List<FhirPatient> generateSamplePatients() {
    return [
      FhirPatient(
        id: 'patient-001',
        resourceType: 'Patient',
        name: [
          const PatientName(
            use: 'official',
            family: 'Smith',
            given: ['John', 'Michael'],
          ),
        ],
        gender: 'male',
        birthDate: '1985-03-15',
        active: true,
        telecom: [
          const ContactPoint(
            system: 'phone',
            value: '+1-555-123-4567',
            use: 'home',
          ),
          const ContactPoint(
            system: 'email',
            value: 'john.smith@email.com',
            use: 'home',
          ),
        ],
        address: [
          const Address(
            use: 'home',
            type: 'physical',
            line: ['123 Main Street', 'Apt 4B'],
            city: 'New York',
            state: 'NY',
            postalCode: '10001',
            country: 'US',
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(days: 1)),
      ),

      FhirPatient(
        id: 'patient-002',
        resourceType: 'Patient',
        name: [
          const PatientName(
            use: 'official',
            family: 'Johnson',
            given: ['Sarah', 'Elizabeth'],
          ),
        ],
        gender: 'female',
        birthDate: '1992-07-22',
        active: true,
        telecom: [
          const ContactPoint(
            system: 'phone',
            value: '+1-555-987-6543',
            use: 'mobile',
          ),
          const ContactPoint(
            system: 'email',
            value: 'sarah.johnson@email.com',
            use: 'work',
          ),
        ],
        address: [
          const Address(
            use: 'home',
            type: 'physical',
            line: ['456 Oak Avenue'],
            city: 'Los Angeles',
            state: 'CA',
            postalCode: '90210',
            country: 'US',
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(hours: 12)),
      ),

      FhirPatient(
        id: 'patient-003',
        resourceType: 'Patient',
        name: [
          const PatientName(
            use: 'official',
            family: 'Williams',
            given: ['Robert', 'James'],
          ),
        ],
        gender: 'male',
        birthDate: '1978-11-08',
        active: true,
        telecom: [
          const ContactPoint(
            system: 'phone',
            value: '+1-555-456-7890',
            use: 'work',
          ),
        ],
        address: [
          const Address(
            use: 'home',
            type: 'physical',
            line: ['789 Pine Street'],
            city: 'Chicago',
            state: 'IL',
            postalCode: '60601',
            country: 'US',
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(days: 3)),
      ),

      FhirPatient(
        id: 'patient-004',
        resourceType: 'Patient',
        name: [
          const PatientName(
            use: 'official',
            family: 'Davis',
            given: ['Emily', 'Rose'],
          ),
        ],
        gender: 'female',
        birthDate: '1995-05-12',
        active: false,
        telecom: [
          const ContactPoint(
            system: 'email',
            value: 'emily.davis@email.com',
            use: 'home',
          ),
        ],
        address: [
          const Address(
            use: 'home',
            type: 'physical',
            line: ['321 Elm Street'],
            city: 'Houston',
            state: 'TX',
            postalCode: '77001',
            country: 'US',
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(days: 7)),
      ),

      FhirPatient(
        id: 'patient-005',
        resourceType: 'Patient',
        name: [
          const PatientName(
            use: 'official',
            family: 'Brown',
            given: ['Michael', 'David'],
          ),
        ],
        gender: 'male',
        birthDate: '1988-09-30',
        active: true,
        telecom: [
          const ContactPoint(
            system: 'phone',
            value: '+1-555-234-5678',
            use: 'mobile',
          ),
          const ContactPoint(
            system: 'email',
            value: 'michael.brown@email.com',
            use: 'work',
          ),
        ],
        address: [
          const Address(
            use: 'home',
            type: 'physical',
            line: ['654 Maple Drive'],
            city: 'Phoenix',
            state: 'AZ',
            postalCode: '85001',
            country: 'US',
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    ];
  }

  /// Generate sample observations for a patient
  static List<FhirObservation> generateSampleObservations(String patientId) {
    final baseDate = DateTime.now();

    return [
      FhirObservation(
        id: 'obs-${patientId}-001',
        resourceType: 'Observation',
        status: 'final',
        category: const CodeableConcept(
          coding: [
            Coding(
              system:
                  'http://terminology.hl7.org/CodeSystem/observation-category',
              code: 'vital-signs',
              display: 'Vital Signs',
            ),
          ],
          text: 'Vital Signs',
        ),
        code: const CodeableConcept(
          coding: [
            Coding(
              system: 'http://loinc.org',
              code: '85354-9',
              display: 'Blood pressure panel with all children optional',
            ),
          ],
          text: 'Blood Pressure',
          display: 'Blood Pressure',
        ),
        subject: 'Patient/$patientId',
        effectiveDateTime: baseDate.subtract(const Duration(days: 1)),
        component: [
          const ObservationComponent(
            code: CodeableConcept(
              coding: [
                Coding(
                  system: 'http://loinc.org',
                  code: '8480-6',
                  display: 'Systolic blood pressure',
                ),
              ],
              text: 'Systolic BP',
            ),
            valueQuantity: ObservationValue(
              value: 120,
              unit: 'mmHg',
              system: 'http://unitsofmeasure.org',
              code: 'mm[Hg]',
            ),
          ),
          const ObservationComponent(
            code: CodeableConcept(
              coding: [
                Coding(
                  system: 'http://loinc.org',
                  code: '8462-4',
                  display: 'Diastolic blood pressure',
                ),
              ],
              text: 'Diastolic BP',
            ),
            valueQuantity: ObservationValue(
              value: 80,
              unit: 'mmHg',
              system: 'http://unitsofmeasure.org',
              code: 'mm[Hg]',
            ),
          ),
        ],
        lastUpdated: baseDate.subtract(const Duration(days: 1)),
      ),

      FhirObservation(
        id: 'obs-${patientId}-002',
        resourceType: 'Observation',
        status: 'final',
        category: const CodeableConcept(
          coding: [
            Coding(
              system:
                  'http://terminology.hl7.org/CodeSystem/observation-category',
              code: 'vital-signs',
              display: 'Vital Signs',
            ),
          ],
          text: 'Vital Signs',
        ),
        code: const CodeableConcept(
          coding: [
            Coding(
              system: 'http://loinc.org',
              code: '29463-7',
              display: 'Body Weight',
            ),
          ],
          text: 'Body Weight',
          display: 'Body Weight',
        ),
        subject: 'Patient/$patientId',
        effectiveDateTime: baseDate.subtract(const Duration(days: 2)),
        valueQuantity: const ObservationValue(
          value: 70.5,
          unit: 'kg',
          system: 'http://unitsofmeasure.org',
          code: 'kg',
        ),
        lastUpdated: baseDate.subtract(const Duration(days: 2)),
      ),

      FhirObservation(
        id: 'obs-${patientId}-003',
        resourceType: 'Observation',
        status: 'final',
        category: const CodeableConcept(
          coding: [
            Coding(
              system:
                  'http://terminology.hl7.org/CodeSystem/observation-category',
              code: 'vital-signs',
              display: 'Vital Signs',
            ),
          ],
          text: 'Vital Signs',
        ),
        code: const CodeableConcept(
          coding: [
            Coding(
              system: 'http://loinc.org',
              code: '8302-2',
              display: 'Body height',
            ),
          ],
          text: 'Body Height',
          display: 'Body Height',
        ),
        subject: 'Patient/$patientId',
        effectiveDateTime: baseDate.subtract(const Duration(days: 3)),
        valueQuantity: const ObservationValue(
          value: 175,
          unit: 'cm',
          system: 'http://unitsofmeasure.org',
          code: 'cm',
        ),
        lastUpdated: baseDate.subtract(const Duration(days: 3)),
      ),

      FhirObservation(
        id: 'obs-${patientId}-004',
        resourceType: 'Observation',
        status: 'final',
        category: const CodeableConcept(
          coding: [
            Coding(
              system:
                  'http://terminology.hl7.org/CodeSystem/observation-category',
              code: 'laboratory',
              display: 'Laboratory',
            ),
          ],
          text: 'Laboratory',
        ),
        code: const CodeableConcept(
          coding: [
            Coding(
              system: 'http://loinc.org',
              code: '2093-3',
              display: 'Cholesterol [Mass/volume] in Serum or Plasma',
            ),
          ],
          text: 'Total Cholesterol',
          display: 'Total Cholesterol',
        ),
        subject: 'Patient/$patientId',
        effectiveDateTime: baseDate.subtract(const Duration(days: 7)),
        valueQuantity: const ObservationValue(
          value: 180,
          unit: 'mg/dL',
          system: 'http://unitsofmeasure.org',
          code: 'mg/dL',
        ),
        lastUpdated: baseDate.subtract(const Duration(days: 7)),
      ),
    ];
  }

  /// Generate all sample observations for all patients
  static List<FhirObservation> generateAllSampleObservations() {
    final patients = generateSamplePatients();
    final allObservations = <FhirObservation>[];

    for (final patient in patients) {
      allObservations.addAll(generateSampleObservations(patient.id));
    }

    return allObservations;
  }

  /// Get sample patient by ID
  static FhirPatient? getSamplePatientById(String id) {
    final patients = generateSamplePatients();
    try {
      return patients.firstWhere((patient) => patient.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get sample observations for a specific patient
  static List<FhirObservation> getSampleObservationsForPatient(
    String patientId,
  ) {
    return generateSampleObservations(patientId);
  }

  /// Search sample patients by name
  static List<FhirPatient> searchSamplePatientsByName(String query) {
    if (query.isEmpty) return generateSamplePatients();

    final patients = generateSamplePatients();
    final lowerQuery = query.toLowerCase();

    return patients.where((patient) {
      final displayName = patient.displayName.toLowerCase();
      return displayName.contains(lowerQuery);
    }).toList();
  }
}
