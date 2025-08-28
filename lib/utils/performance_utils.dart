import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Performance utilities for moving heavy operations off the main thread
class PerformanceUtils {
  /// Process JSON data in a background isolate
  static Future<Map<String, dynamic>> processJsonInBackground(
    String jsonString,
  ) async {
    return await compute(_parseJson, jsonString);
  }

  /// Process list of JSON objects in background
  static Future<List<Map<String, dynamic>>> processJsonListInBackground(
    String jsonString,
  ) async {
    return await compute(_parseJsonList, jsonString);
  }

  /// Compress/decompress data in background
  static Future<List<int>> compressDataInBackground(String data) async {
    return await compute(_compressData, data);
  }

  /// Process image data in background
  static Future<Uint8List> processImageInBackground(Uint8List imageData) async {
    return await compute(_processImage, imageData);
  }

  /// Batch process operations to avoid blocking UI
  static Future<List<T>> batchProcess<T, R>(
    List<R> items,
    Future<T> Function(R) processor, {
    int batchSize = 10,
    Duration delay = const Duration(milliseconds: 1),
  }) async {
    final results = <T>[];

    for (int i = 0; i < items.length; i += batchSize) {
      final batch = items.skip(i).take(batchSize);
      final batchResults = await Future.wait(
        batch.map((item) => processor(item)),
      );
      results.addAll(batchResults);

      // Small delay to prevent blocking UI
      if (i + batchSize < items.length) {
        await Future.delayed(delay);
      }
    }

    return results;
  }

  /// Debounce function calls to reduce excessive operations
  static Timer? _debounceTimer;
  static void debounce(
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, callback);
  }

  /// Throttle function calls to limit frequency
  static DateTime? _lastThrottleTime;
  static void throttle(
    VoidCallback callback, {
    Duration interval = const Duration(milliseconds: 100),
  }) {
    final now = DateTime.now();
    if (_lastThrottleTime == null ||
        now.difference(_lastThrottleTime!) >= interval) {
      _lastThrottleTime = now;
      callback();
    }
  }

  /// Memory-efficient list processing
  static Stream<T> processLargeListAsStream<T, R>(
    List<R> items,
    T Function(R) processor,
  ) async* {
    for (final item in items) {
      yield processor(item);
      // Allow other operations to run
      await Future.delayed(Duration.zero);
    }
  }

  /// Cache expensive computations
  static final Map<String, dynamic> _cache = {};
  static T? getCached<T>(String key) {
    return _cache[key] as T?;
  }

  static void setCached<T>(String key, T value) {
    _cache[key] = value;
  }

  static void clearCache() {
    _cache.clear();
  }

  /// Monitor frame rendering performance
  static void startFrameMonitoring() {
    if (kDebugMode) {
      WidgetsBinding.instance.addTimingsCallback((timings) {
        for (final timing in timings) {
          final frameTime = timing.totalSpan.inMilliseconds;
          if (frameTime > 16) {
            // More than 16ms = dropped frame
            debugPrint('🐌 Slow frame detected: ${frameTime}ms');
          }
        }
      });
    }
  }

  /// Measure widget build time
  static Future<T> measureBuildTime<T>(
    String widgetName,
    Future<T> Function() builder,
  ) async {
    if (!kDebugMode) return await builder();

    final stopwatch = Stopwatch()..start();
    final result = await builder();
    stopwatch.stop();

    debugPrint('⏱️ $widgetName build time: ${stopwatch.elapsedMilliseconds}ms');
    return result;
  }
}

// Background isolate functions
Map<String, dynamic> _parseJson(String jsonString) {
  return json.decode(jsonString) as Map<String, dynamic>;
}

List<Map<String, dynamic>> _parseJsonList(String jsonString) {
  final decoded = json.decode(jsonString);
  if (decoded is List) {
    return decoded.cast<Map<String, dynamic>>();
  }
  return [decoded as Map<String, dynamic>];
}

List<int> _compressData(String data) {
  // Simple compression example - in real app use gzip
  return utf8.encode(data);
}

Uint8List _processImage(Uint8List imageData) {
  // Image processing logic here
  // For example: resize, compress, apply filters
  return imageData;
}

/// Widget performance analyzer
class PerformanceAnalyzer {
  static final Map<String, List<int>> _buildTimes = {};

  static void recordBuildTime(String widgetName, int milliseconds) {
    _buildTimes.putIfAbsent(widgetName, () => []).add(milliseconds);
  }

  static void printAnalysis() {
    if (!kDebugMode) return;

    debugPrint('\n📊 Widget Performance Analysis:');
    debugPrint('=' * 50);

    for (final entry in _buildTimes.entries) {
      final times = entry.value;
      final average = times.reduce((a, b) => a + b) / times.length;
      final max = times.reduce((a, b) => a > b ? a : b);
      final min = times.reduce((a, b) => a < b ? a : b);

      debugPrint('${entry.key}:');
      debugPrint('  Builds: ${times.length}');
      debugPrint('  Average: ${average.toStringAsFixed(1)}ms');
      debugPrint('  Min: ${min}ms, Max: ${max}ms');

      if (average > 16) {
        debugPrint('  ⚠️ SLOW WIDGET - Consider optimization');
      }
      debugPrint('');
    }
  }

  static void clearAnalysis() {
    _buildTimes.clear();
  }
}

/// Memory usage monitor
class MemoryMonitor {
  static Timer? _monitorTimer;

  static void startMonitoring({
    Duration interval = const Duration(seconds: 5),
  }) {
    if (!kDebugMode) return;

    _monitorTimer?.cancel();
    _monitorTimer = Timer.periodic(interval, (_) {
      _checkMemoryUsage();
    });
  }

  static void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  static void _checkMemoryUsage() {
    // In a real app, you'd use platform channels to get actual memory usage
    // This is a simplified example
    debugPrint('🧠 Memory check at ${DateTime.now()}');

    // Check cache size
    final cacheSize = PerformanceUtils._cache.length;
    if (cacheSize > 100) {
      debugPrint('⚠️ Large cache detected: $cacheSize items');
    }
  }
}

/// Network request optimizer
class NetworkOptimizer {
  static final Map<String, dynamic> _requestCache = {};
  static final Map<String, Timer> _requestTimers = {};

  /// Cache network responses to avoid duplicate requests
  static Future<T?> getCachedResponse<T>(String key) async {
    return _requestCache[key] as T?;
  }

  static void setCachedResponse<T>(
    String key,
    T response, {
    Duration ttl = const Duration(minutes: 5),
  }) {
    _requestCache[key] = response;

    // Auto-expire cache entry
    _requestTimers[key]?.cancel();
    _requestTimers[key] = Timer(ttl, () {
      _requestCache.remove(key);
      _requestTimers.remove(key);
    });
  }

  /// Batch multiple requests together
  static Future<List<T>> batchRequests<T>(
    List<Future<T>> requests, {
    int maxConcurrent = 3,
  }) async {
    final results = <T>[];

    for (int i = 0; i < requests.length; i += maxConcurrent) {
      final batch = requests.skip(i).take(maxConcurrent);
      final batchResults = await Future.wait(batch);
      results.addAll(batchResults);
    }

    return results;
  }

  static void clearCache() {
    _requestCache.clear();
    for (final timer in _requestTimers.values) {
      timer.cancel();
    }
    _requestTimers.clear();
  }
}
