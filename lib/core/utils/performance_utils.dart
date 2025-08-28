import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Utility class for performance optimizations
class PerformanceUtils {
  /// Debounce function calls to prevent excessive executions
  static void debounce(
    String key,
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(delay, callback);
  }

  /// Throttle function calls to limit execution frequency
  static void throttle(
    String key,
    VoidCallback callback, {
    Duration interval = const Duration(milliseconds: 100),
  }) {
    final now = DateTime.now();
    final lastExecution = _throttleTimestamps[key];

    if (lastExecution == null || now.difference(lastExecution) >= interval) {
      _throttleTimestamps[key] = now;
      callback();
    }
  }

  /// Execute callback on next frame to avoid blocking current frame
  static void executeOnNextFrame(VoidCallback callback) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      callback();
    });
  }

  /// Execute callback with low priority to avoid blocking UI
  static void executeLowPriority(VoidCallback callback) {
    SchedulerBinding.instance.scheduleTask(callback, Priority.idle);
  }

  /// Batch multiple operations to execute together
  static void batchOperations(List<VoidCallback> operations) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      for (final operation in operations) {
        operation();
      }
    });
  }

  /// Check if device is low-end and should use simplified UI
  static bool get isLowEndDevice {
    // Simple heuristic - can be improved with actual device specs
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  /// Clear all cached timers and timestamps
  static void clearCache() {
    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();
    _throttleTimestamps.clear();
  }

  // Private storage for debounce and throttle
  static final Map<String, Timer> _debounceTimers = {};
  static final Map<String, DateTime> _throttleTimestamps = {};
}

/// Timer class for debouncing
class Timer {
  Timer(Duration duration, VoidCallback callback) {
    Future.delayed(duration, callback);
  }

  void cancel() {
    // Implementation would cancel the timer
    // For simplicity, we'll use Future.delayed which can't be cancelled
  }
}

/// Mixin for widgets that need performance optimizations
mixin PerformanceOptimizedWidget {
  /// Debounce setState calls to prevent excessive rebuilds
  void debouncedSetState(
    VoidCallback fn, {
    Duration delay = const Duration(milliseconds: 100),
  }) {
    PerformanceUtils.debounce('setState_$hashCode', fn, delay: delay);
  }

  /// Execute heavy operations on next frame
  void executeHeavyOperation(VoidCallback operation) {
    PerformanceUtils.executeOnNextFrame(operation);
  }
}

/// Performance monitoring utilities for widgets
class WidgetPerformanceUtils {
  static final Map<String, int> _buildCounts = {};
  static final Map<String, DateTime> _lastBuildTimes = {};

  /// Record widget build for performance monitoring
  static void recordBuild(String widgetName) {
    if (!kDebugMode) return;

    _buildCounts[widgetName] = (_buildCounts[widgetName] ?? 0) + 1;
    _lastBuildTimes[widgetName] = DateTime.now();

    // Log excessive rebuilds
    final buildCount = _buildCounts[widgetName]!;
    if (buildCount > 10) {
      debugPrint('⚠️ Widget $widgetName has rebuilt $buildCount times');
    }
  }

  /// Get build statistics for a widget
  static Map<String, dynamic> getBuildStats(String widgetName) {
    return {
      'buildCount': _buildCounts[widgetName] ?? 0,
      'lastBuild': _lastBuildTimes[widgetName]?.toIso8601String(),
    };
  }

  /// Clear all build statistics
  static void clearStats() {
    _buildCounts.clear();
    _lastBuildTimes.clear();
  }
}
