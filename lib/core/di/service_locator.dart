import '../../services/hive_service.dart';
import '../../services/fhir_api_service.dart';
import '../../services/mock_fhir_api_service.dart';
import '../../services/fhir_api_interface.dart';
import '../../repositories/local/patient_local_repository.dart';
import '../../repositories/local/observation_local_repository.dart';
import '../../repositories/patient_repository.dart';
import '../../repositories/observation_repository.dart';
import '../../blocs/patient/patient_bloc.dart';
import '../../blocs/observation/observation_bloc.dart';

/// Service Locator for dependency injection
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // Services
  late final FhirApiInterface _apiService;
  late final MockFhirApiService _mockApiService;
  
  // Local Repositories
  late final PatientLocalRepository _patientLocalRepository;
  late final ObservationLocalRepository _observationLocalRepository;
  
  // Main Repositories
  late final PatientRepository _patientRepository;
  late final ObservationRepository _observationRepository;
  
  // BLoCs
  PatientBloc? _patientBloc;
  ObservationBloc? _observationBloc;

  bool _isInitialized = false;

  /// Initialize all services and repositories
  Future<void> init({bool useMockApi = true}) async {
    if (_isInitialized) return;

    // Initialize Hive
    await HiveService.init();

    // Initialize API services
    _apiService = FhirApiService();
    _mockApiService = MockFhirApiService();

    // Initialize local repositories
    _patientLocalRepository = PatientLocalRepository();
    _observationLocalRepository = ObservationLocalRepository();

    // Initialize main repositories
    _patientRepository = PatientRepository(
      apiService: useMockApi ? _mockApiService : _apiService,
      localRepository: _patientLocalRepository,
    );

    _observationRepository = ObservationRepository(
      apiService: useMockApi ? _mockApiService : _apiService,
      localRepository: _observationLocalRepository,
    );

    _isInitialized = true;
  }

  /// Get Patient Repository
  PatientRepository get patientRepository {
    _ensureInitialized();
    return _patientRepository;
  }

  /// Get Observation Repository
  ObservationRepository get observationRepository {
    _ensureInitialized();
    return _observationRepository;
  }

  /// Get Patient BLoC (singleton)
  PatientBloc get patientBloc {
    _ensureInitialized();
    _patientBloc ??= PatientBloc(repository: _patientRepository);
    return _patientBloc!;
  }

  /// Get Observation BLoC (singleton)
  ObservationBloc get observationBloc {
    _ensureInitialized();
    _observationBloc ??= ObservationBloc();
    return _observationBloc!;
  }

  /// Get API Service
  FhirApiInterface get apiService {
    _ensureInitialized();
    return _apiService;
  }

  /// Get Mock API Service
  MockFhirApiService get mockApiService {
    _ensureInitialized();
    return _mockApiService;
  }

  /// Get Patient Local Repository
  PatientLocalRepository get patientLocalRepository {
    _ensureInitialized();
    return _patientLocalRepository;
  }

  /// Get Observation Local Repository
  ObservationLocalRepository get observationLocalRepository {
    _ensureInitialized();
    return _observationLocalRepository;
  }

  /// Create a new Patient BLoC instance
  PatientBloc createPatientBloc() {
    _ensureInitialized();
    return PatientBloc(repository: _patientRepository);
  }

  /// Create a new Observation BLoC instance
  ObservationBloc createObservationBloc() {
    _ensureInitialized();
    return ObservationBloc();
  }

  /// Reset all data (for testing)
  Future<void> resetAllData() async {
    _ensureInitialized();
    
    // Clear Hive data
    await HiveService.clearAll();
    
    // Reset mock API data
    _mockApiService.resetMockData();
    
    // Close and recreate BLoCs
    await _patientBloc?.close();
    await _observationBloc?.close();
    _patientBloc = null;
    _observationBloc = null;
  }

  /// Get database statistics
  Map<String, dynamic> getStats() {
    _ensureInitialized();
    
    final hiveStats = HiveService.getStats();
    final mockApiStats = _mockApiService.getStats();
    
    return {
      'hive': hiveStats,
      'mock_api': mockApiStats,
      'is_initialized': _isInitialized,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Check if service locator is initialized
  bool get isInitialized => _isInitialized;

  /// Dispose all resources
  Future<void> dispose() async {
    if (!_isInitialized) return;

    // Close BLoCs
    await _patientBloc?.close();
    await _observationBloc?.close();
    
    // Dispose API services
    _apiService.dispose();
    _mockApiService.dispose();
    
    // Close Hive
    await HiveService.close();
    
    _isInitialized = false;
    _patientBloc = null;
    _observationBloc = null;
  }

  /// Ensure service locator is initialized
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError(
        'ServiceLocator is not initialized. Call ServiceLocator().init() first.',
      );
    }
  }

  /// Switch between mock and real API
  Future<void> switchApiMode({required bool useMockApi}) async {
    if (!_isInitialized) return;

    // Close existing BLoCs
    await _patientBloc?.close();
    await _observationBloc?.close();
    _patientBloc = null;
    _observationBloc = null;

    // Recreate repositories with new API service
    _patientRepository = PatientRepository(
      apiService: useMockApi ? _mockApiService : _apiService,
      localRepository: _patientLocalRepository,
    );

    _observationRepository = ObservationRepository(
      apiService: useMockApi ? _mockApiService : _apiService,
      localRepository: _observationLocalRepository,
    );
  }

  /// Add sample data to mock API
  void addSampleData() {
    _ensureInitialized();
    _mockApiService.addSampleData();
  }

  /// Export all data
  Map<String, dynamic> exportData() {
    _ensureInitialized();
    return HiveService.exportData();
  }

  /// Import data
  Future<void> importData(Map<String, dynamic> data) async {
    _ensureInitialized();
    await HiveService.importData(data);
  }
}
