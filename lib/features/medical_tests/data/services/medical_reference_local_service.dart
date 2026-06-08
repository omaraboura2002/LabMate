import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/critical_threshold.dart';
import '../../domain/entities/lifestyle_recommendation.dart';
import '../../domain/entities/medical_test_definition.dart';
import '../../domain/entities/pre_test_instruction.dart';
import '../../domain/entities/reference_range.dart';
import '../../domain/entities/simple_explanation.dart';
import '../../domain/entities/test_restriction.dart';

class MedicalReferenceLocalService {
  Map<String, dynamic>? _cachedDataset;

  Future<List<MedicalTestDefinition>> fetchMedicalTests() async {
    final dataset = await _loadDataset();
    final items = (dataset['medical_tests'] as List? ?? const []);
    try {
      final tests = items
          .map(
            (item) => MedicalTestDefinition.fromMap(
              item['id'] as String,
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
      debugPrint(
        'MedicalReferenceLocalService: loaded ${tests.length} tests from local JSON fallback.',
      );
      return tests;
    } catch (error) {
      debugPrint(
        'MedicalReferenceLocalService: failed to parse local medical tests JSON. error=$error',
      );
      rethrow;
    }
  }

  Future<MedicalReferenceLocalBundle?> fetchReferenceBundle(String testId) async {
    final dataset = await _loadDataset();

    try {
      MedicalTestDefinition? findTest() => _findOne(
            dataset['medical_tests'],
            testId,
            MedicalTestDefinition.fromMap,
          );
      ReferenceRange? findRange() => _findOne(
            dataset['reference_ranges'],
            testId,
            ReferenceRange.fromMap,
          );
      CriticalThreshold? findThreshold() => _findOne(
            dataset['critical_thresholds'],
            testId,
            CriticalThreshold.fromMap,
          );
      PreTestInstruction? findInstruction() => _findOne(
            dataset['pre_test_instructions'],
            testId,
            PreTestInstruction.fromMap,
          );
      TestRestriction? findRestriction() => _findOne(
            dataset['restrictions'],
            testId,
            TestRestriction.fromMap,
          );
      SimpleExplanation? findExplanation() => _findOne(
            dataset['simple_explanations'],
            testId,
            SimpleExplanation.fromMap,
          );
      LifestyleRecommendation? findRecommendation() => _findOne(
            dataset['lifestyle_recommendations'],
            testId,
            LifestyleRecommendation.fromMap,
          );

      final test = findTest();
      final range = findRange();
      final threshold = findThreshold();
      final instruction = findInstruction();
      final restriction = findRestriction();
      final explanation = findExplanation();
      final recommendation = findRecommendation();

      if (test == null ||
          range == null ||
          threshold == null ||
          instruction == null ||
          restriction == null ||
          explanation == null ||
          recommendation == null) {
        return null;
      }

      return MedicalReferenceLocalBundle(
        test: test,
        referenceRange: range,
        criticalThreshold: threshold,
        preTestInstruction: instruction,
        restriction: restriction,
        simpleExplanation: explanation,
        lifestyleRecommendation: recommendation,
      );
    } catch (error) {
      debugPrint(
        'MedicalReferenceLocalService: failed to parse local reference bundle for $testId. error=$error',
      );
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _loadDataset() async {
    if (_cachedDataset != null) {
      return _cachedDataset!;
    }

    final raw =
        await rootBundle.loadString('assets/data/medical_reference_dataset.json');
    _cachedDataset = jsonDecode(raw) as Map<String, dynamic>;
    debugPrint('MedicalReferenceLocalService: dataset JSON loaded successfully.');
    return _cachedDataset!;
  }

  T? _findOne<T>(
    dynamic source,
    String testId,
    T Function(String id, Map<String, dynamic> map) factory,
  ) {
    final items = (source as List? ?? const []);
    for (final item in items) {
      final map = Map<String, dynamic>.from(item as Map);
      if ((map['testId'] as String?) == testId || (map['id'] as String?) == testId) {
        return factory(map['id'] as String, map);
      }
    }
    return null;
  }
}

class MedicalReferenceLocalBundle {
  const MedicalReferenceLocalBundle({
    required this.test,
    required this.referenceRange,
    required this.criticalThreshold,
    required this.preTestInstruction,
    required this.restriction,
    required this.simpleExplanation,
    required this.lifestyleRecommendation,
  });

  final MedicalTestDefinition test;
  final ReferenceRange referenceRange;
  final CriticalThreshold criticalThreshold;
  final PreTestInstruction preTestInstruction;
  final TestRestriction restriction;
  final SimpleExplanation simpleExplanation;
  final LifestyleRecommendation lifestyleRecommendation;
}
