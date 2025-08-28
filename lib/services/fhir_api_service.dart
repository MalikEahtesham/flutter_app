import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/fhir_patient.dart';
import '../models/fhir_observation.dart';
import '../models/fhir_bundle.dart';
import 'fhir_api_interface.dart';

/// Service class for FHIR API communication
/// Note: Using public HAPI FHIR server for demo purposes
class FhirApiService implements FhirApiInterface {
  static const String _baseUrl = 'https://hapi.fhir.org/baseR4';
  static const Duration _timeout = Duration(seconds: 30);

  final http.Client _client;

  FhirApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Get all patients from FHIR server
  @override
  Future<List<FhirPatient>> getPatients({
    int? count,
    String? searchParams,
  }) async {
    try {
      final uri = _buildUri(
        '/Patient',
        queryParams: {
          if (count != null) '_count': count.toString(),
          if (searchParams != null) ...Uri.splitQueryString(searchParams),
        },
      );

      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final bundle = FhirBundle.fromJson(json.decode(response.body));
        return _extractPatientsFromBundle(bundle);
      } else {
        throw HttpException('Failed to get patients: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to get patients: $e');
    }
  }

  /// Get patient by ID from FHIR server
  @override
  Future<FhirPatient?> getPatientById(String id) async {
    try {
      final uri = _buildUri('/Patient/$id');
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        return FhirPatient.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw HttpException('Failed to get patient: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to get patient by ID: $e');
    }
  }

  /// Create new patient on FHIR server
  @override
  Future<FhirPatient> createPatient(FhirPatient patient) async {
    try {
      final uri = _buildUri('/Patient');
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/fhir+json'},
            body: json.encode(patient.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        return FhirPatient.fromJson(json.decode(response.body));
      } else {
        throw HttpException('Failed to create patient: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to create patient: $e');
    }
  }

  /// Update patient on FHIR server
  @override
  Future<FhirPatient> updatePatient(FhirPatient patient) async {
    try {
      final uri = _buildUri('/Patient/${patient.id}');
      final response = await _client
          .put(
            uri,
            headers: {'Content-Type': 'application/fhir+json'},
            body: json.encode(patient.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return FhirPatient.fromJson(json.decode(response.body));
      } else {
        throw HttpException('Failed to update patient: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to update patient: $e');
    }
  }

  /// Delete patient from FHIR server
  @override
  Future<void> deletePatient(String id) async {
    try {
      final uri = _buildUri('/Patient/$id');
      final response = await _client.delete(uri).timeout(_timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw HttpException('Failed to delete patient: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to delete patient: $e');
    }
  }

  /// Get observations for a patient from FHIR server
  @override
  Future<List<FhirObservation>> getObservationsForPatient(
    String patientId, {
    int? count,
    String? category,
  }) async {
    try {
      final uri = _buildUri(
        '/Observation',
        queryParams: {
          'subject': 'Patient/$patientId',
          if (count != null) '_count': count.toString(),
          if (category != null) 'category': category,
        },
      );

      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final bundle = FhirBundle.fromJson(json.decode(response.body));
        return _extractObservationsFromBundle(bundle);
      } else {
        throw HttpException(
          'Failed to get observations: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to get observations for patient: $e');
    }
  }

  /// Get observation by ID from FHIR server
  @override
  Future<FhirObservation?> getObservationById(String id) async {
    try {
      final uri = _buildUri('/Observation/$id');
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        return FhirObservation.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw HttpException(
          'Failed to get observation: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to get observation by ID: $e');
    }
  }

  /// Create new observation on FHIR server
  @override
  Future<FhirObservation> createObservation(FhirObservation observation) async {
    try {
      final uri = _buildUri('/Observation');
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/fhir+json'},
            body: json.encode(observation.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        return FhirObservation.fromJson(json.decode(response.body));
      } else {
        throw HttpException(
          'Failed to create observation: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to create observation: $e');
    }
  }

  /// Update observation on FHIR server
  @override
  Future<FhirObservation> updateObservation(FhirObservation observation) async {
    try {
      final uri = _buildUri('/Observation/${observation.id}');
      final response = await _client
          .put(
            uri,
            headers: {'Content-Type': 'application/fhir+json'},
            body: json.encode(observation.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return FhirObservation.fromJson(json.decode(response.body));
      } else {
        throw HttpException(
          'Failed to update observation: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to update observation: $e');
    }
  }

  /// Delete observation from FHIR server
  @override
  Future<void> deleteObservation(String id) async {
    try {
      final uri = _buildUri('/Observation/$id');
      final response = await _client.delete(uri).timeout(_timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw HttpException(
          'Failed to delete observation: ${response.statusCode}',
        );
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to delete observation: $e');
    }
  }

  /// Check server connectivity
  @override
  Future<bool> checkConnectivity() async {
    try {
      final uri = _buildUri('/metadata');
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Build URI with query parameters
  Uri _buildUri(String path, {Map<String, String>? queryParams}) {
    return Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
  }

  /// Extract patients from FHIR bundle
  List<FhirPatient> _extractPatientsFromBundle(FhirBundle bundle) {
    if (bundle.entry == null) return [];

    return bundle.entry!
        .where((entry) => entry.resource != null)
        .map((entry) => FhirPatient.fromJson(entry.resource!))
        .toList();
  }

  /// Extract observations from FHIR bundle
  List<FhirObservation> _extractObservationsFromBundle(FhirBundle bundle) {
    if (bundle.entry == null) return [];

    return bundle.entry!
        .where((entry) => entry.resource != null)
        .map((entry) => FhirObservation.fromJson(entry.resource!))
        .toList();
  }

  /// Dispose resources
  @override
  void dispose() {
    _client.close();
  }
}
