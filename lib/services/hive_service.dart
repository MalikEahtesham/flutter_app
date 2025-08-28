import 'package:hive_flutter/hive_flutter.dart';
import '../models/fhir_patient.dart';
import '../models/fhir_observation.dart';

/// Service class for managing Hive local storage
class HiveService {
  static const String _patientsBoxName = 'patients';
  static const String _observationsBoxName = 'observations';
  static const String _settingsBoxName = 'settings';

  static Box<FhirPatient>? _patientsBox;
  static Box<FhirObservation>? _observationsBox;
  static Box<dynamic>? _settingsBox;

  /// Initialize Hive and register adapters
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register type adapters
    _registerAdapters();

    // Open boxes
    await _openBoxes();
  }

  /// Register all Hive type adapters
  static void _registerAdapters() {
    // Register Patient model adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FhirPatientAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PatientNameAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ContactPointAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(AddressAdapter());
    }

    // Register Observation model adapters
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(FhirObservationAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(CodeableConceptAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(CodingAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(ObservationValueAdapter());
    }
    if (!Hive.isAdapterRegistered(8)) {
      Hive.registerAdapter(ObservationComponentAdapter());
    }
  }

  /// Open all required Hive boxes
  static Future<void> _openBoxes() async {
    _patientsBox = await Hive.openBox<FhirPatient>(_patientsBoxName);
    _observationsBox = await Hive.openBox<FhirObservation>(_observationsBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  /// Get patients box
  static Box<FhirPatient> get patientsBox {
    if (_patientsBox == null || !_patientsBox!.isOpen) {
      throw Exception('Patients box is not initialized. Call HiveService.init() first.');
    }
    return _patientsBox!;
  }

  /// Get observations box
  static Box<FhirObservation> get observationsBox {
    if (_observationsBox == null || !_observationsBox!.isOpen) {
      throw Exception('Observations box is not initialized. Call HiveService.init() first.');
    }
    return _observationsBox!;
  }

  /// Get settings box
  static Box<dynamic> get settingsBox {
    if (_settingsBox == null || !_settingsBox!.isOpen) {
      throw Exception('Settings box is not initialized. Call HiveService.init() first.');
    }
    return _settingsBox!;
  }

  /// Close all boxes
  static Future<void> close() async {
    await _patientsBox?.close();
    await _observationsBox?.close();
    await _settingsBox?.close();
  }

  /// Clear all data (for testing purposes)
  static Future<void> clearAll() async {
    await patientsBox.clear();
    await observationsBox.clear();
    await settingsBox.clear();
  }

  /// Get last sync timestamp
  static DateTime? getLastSyncTime() {
    final timestamp = settingsBox.get('last_sync_time');
    return timestamp != null ? DateTime.parse(timestamp) : null;
  }

  /// Set last sync timestamp
  static Future<void> setLastSyncTime(DateTime timestamp) async {
    await settingsBox.put('last_sync_time', timestamp.toIso8601String());
  }

  /// Check if offline mode is enabled
  static bool isOfflineMode() {
    return settingsBox.get('offline_mode', defaultValue: false);
  }

  /// Set offline mode
  static Future<void> setOfflineMode(bool enabled) async {
    await settingsBox.put('offline_mode', enabled);
  }

  /// Get app version for migration purposes
  static String? getAppVersion() {
    return settingsBox.get('app_version');
  }

  /// Set app version
  static Future<void> setAppVersion(String version) async {
    await settingsBox.put('app_version', version);
  }

  /// Database statistics
  static Map<String, int> getStats() {
    return {
      'patients_count': patientsBox.length,
      'observations_count': observationsBox.length,
      'settings_count': settingsBox.length,
    };
  }

  /// Export data for backup
  static Map<String, dynamic> exportData() {
    return {
      'patients': patientsBox.values.map((p) => p.toJson()).toList(),
      'observations': observationsBox.values.map((o) => o.toJson()).toList(),
      'settings': Map<String, dynamic>.from(settingsBox.toMap()),
      'exported_at': DateTime.now().toIso8601String(),
    };
  }

  /// Import data from backup
  static Future<void> importData(Map<String, dynamic> data) async {
    // Clear existing data
    await clearAll();

    // Import patients
    if (data['patients'] != null) {
      final patients = (data['patients'] as List)
          .map((json) => FhirPatient.fromJson(json))
          .toList();
      
      for (final patient in patients) {
        await patientsBox.put(patient.id, patient);
      }
    }

    // Import observations
    if (data['observations'] != null) {
      final observations = (data['observations'] as List)
          .map((json) => FhirObservation.fromJson(json))
          .toList();
      
      for (final observation in observations) {
        await observationsBox.put(observation.id, observation);
      }
    }

    // Import settings
    if (data['settings'] != null) {
      final settings = data['settings'] as Map<String, dynamic>;
      for (final entry in settings.entries) {
        await settingsBox.put(entry.key, entry.value);
      }
    }
  }
}
