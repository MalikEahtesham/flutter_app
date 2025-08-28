import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:my_app/utils/performance_utils.dart';
import 'package:my_app/widgets/performance_optimized_widgets.dart';

void main() {
  group('Performance Optimizations Tests', () {
    test('PerformanceUtils - JSON processing', () async {
      const testJson = '{"name": "John Doe", "age": 30, "city": "New York"}';
      
      final result = await PerformanceUtils.processJsonInBackground(testJson);
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['name'], equals('John Doe'));
      expect(result['age'], equals(30));
    });

    test('PerformanceUtils - Batch processing', () async {
      final items = List.generate(50, (index) => index);
      
      final results = await PerformanceUtils.batchProcess(
        items,
        (item) async => item * 2,
        batchSize: 10,
      );
      
      expect(results.length, equals(50));
      expect(results[0], equals(0));
      expect(results[49], equals(98));
    });

    test('PerformanceUtils - Caching', () {
      const key = 'test_key';
      const value = 'test_value';
      
      // Test cache set and get
      PerformanceUtils.setCached(key, value);
      final cachedValue = PerformanceUtils.getCached<String>(key);
      
      expect(cachedValue, equals(value));
      
      // Test cache clear
      PerformanceUtils.clearCache();
      final clearedValue = PerformanceUtils.getCached<String>(key);
      
      expect(clearedValue, isNull);
    });

    test('PerformanceUtils - Debounce', () async {
      int callCount = 0;
      void testFunction() {
        callCount++;
      }
      
      // Call debounced function multiple times rapidly
      PerformanceUtils.debounce(testFunction);
      PerformanceUtils.debounce(testFunction);
      PerformanceUtils.debounce(testFunction);
      
      // Wait for debounce delay
      await Future.delayed(const Duration(milliseconds: 350));
      
      // Should only be called once due to debouncing
      expect(callCount, equals(1));
    });

    testWidgets('OptimizedCard renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedCard(
              child: Text('Test Content'),
            ),
          ),
        ),
      );

      expect(find.text('Test Content'), findsOneWidget);
      expect(find.byType(Container), findsOneWidget);
    });

    testWidgets('OptimizedVerificationBanner renders correctly', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedVerificationBanner(
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Unlock Your Medical Records'), findsOneWidget);
      expect(find.byType(InkWell), findsOneWidget);
      
      // Test tap functionality
      await tester.tap(find.byType(InkWell));
      expect(tapped, isTrue);
    });

    testWidgets('OptimizedAppointmentCard renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedAppointmentCard(),
          ),
        ),
      );

      expect(find.text('Dr. Sarah Johnson'), findsOneWidget);
      expect(find.text('General Consultation'), findsOneWidget);
      expect(find.text('Tomorrow, 10:00 AM'), findsOneWidget);
    });

    testWidgets('OptimizedRecentRecordCard renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedRecentRecordCard(),
          ),
        ),
      );

      expect(find.text('No records yet'), findsOneWidget);
      expect(find.text('Complete verification to access your records'), findsOneWidget);
      expect(find.byIcon(Icons.folder_outlined), findsOneWidget);
    });

    testWidgets('OptimizedWellbeingCard renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedWellbeingCard(
              emoji: '🥗',
              category: 'Nutrition',
              title: 'Mindful Eating Habits',
            ),
          ),
        ),
      );

      expect(find.text('🥗'), findsOneWidget);
      expect(find.text('Nutrition'), findsOneWidget);
      expect(find.text('Mindful Eating Habits'), findsOneWidget);
    });

    test('PerformanceAnalyzer - Build time recording', () {
      PerformanceAnalyzer.clearAnalysis();
      
      // Record some build times
      PerformanceAnalyzer.recordBuildTime('TestWidget', 10);
      PerformanceAnalyzer.recordBuildTime('TestWidget', 15);
      PerformanceAnalyzer.recordBuildTime('TestWidget', 20);
      
      // This would print analysis in debug mode
      PerformanceAnalyzer.printAnalysis();
      
      // Clear analysis
      PerformanceAnalyzer.clearAnalysis();
    });

    test('NetworkOptimizer - Response caching', () async {
      const key = 'test_request';
      const response = {'data': 'test_response'};
      
      // Test cache set and get
      NetworkOptimizer.setCachedResponse(key, response);
      final cachedResponse = await NetworkOptimizer.getCachedResponse<Map<String, String>>(key);
      
      expect(cachedResponse, equals(response));
      
      // Test cache clear
      NetworkOptimizer.clearCache();
      final clearedResponse = await NetworkOptimizer.getCachedResponse<Map<String, String>>(key);
      
      expect(clearedResponse, isNull);
    });

    test('NetworkOptimizer - Batch requests', () async {
      final requests = List.generate(5, (index) => 
        Future.delayed(const Duration(milliseconds: 10), () => index));
      
      final results = await NetworkOptimizer.batchRequests(
        requests,
        maxConcurrent: 2,
      );
      
      expect(results.length, equals(5));
      expect(results, equals([0, 1, 2, 3, 4]));
    });
  });

  group('Performance Monitoring Tests', () {
    testWidgets('PerformanceMonitor tracks rebuilds', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PerformanceMonitor(
              name: 'TestWidget',
              child: Text('Monitored Widget'),
            ),
          ),
        ),
      );

      expect(find.text('Monitored Widget'), findsOneWidget);
      
      // Trigger rebuild
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PerformanceMonitor(
              name: 'TestWidget',
              child: Text('Monitored Widget Updated'),
            ),
          ),
        ),
      );

      expect(find.text('Monitored Widget Updated'), findsOneWidget);
    });
  });
}
