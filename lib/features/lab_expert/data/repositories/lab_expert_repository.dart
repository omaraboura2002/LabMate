import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../../medical_tests/domain/entities/critical_threshold.dart';
import '../../../medical_tests/domain/entities/lifestyle_recommendation.dart';
import '../../../medical_tests/domain/entities/medical_test_definition.dart';
import '../../../medical_tests/domain/entities/medical_test_reference.dart';
import '../../../medical_tests/domain/entities/pre_test_instruction.dart';
import '../../../medical_tests/domain/entities/reference_range.dart';
import '../../../medical_tests/domain/entities/simple_explanation.dart';
import '../../../medical_tests/domain/entities/test_restriction.dart';
import '../models/lab_expert_test_draft.dart';

class LabExpertRepository {
  static const _medicalTestsCollection = 'medical_tests';
  static const _referenceRangesCollection = 'reference_ranges';
  static const _criticalThresholdsCollection = 'critical_thresholds';
  static const _preTestInstructionsCollection = 'pre_test_instructions';
  static const _restrictionsCollection = 'restrictions';
  static const _simpleExplanationsCollection = 'simple_explanations';
  static const _recommendationsCollection = 'lifestyle_recommendations';
  static const _logsCollection = 'logs';

  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<LabExpertTestDraft?> fetchDraft(String testId) async {
    if (!isAvailable) {
      throw const LabExpertRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    final testSnapshot =
        await _firestore.collection(_medicalTestsCollection).doc(testId).get();
    if (!testSnapshot.exists) {
      return null;
    }

    if (!_hasCompleteMedicalTestData(testSnapshot.data())) {
      debugPrint(
        'LabExpertRepository: medical test $testId has sparse Firestore data, '
        'falling back to the shared medical reference source for editing.',
      );
      return null;
    }

    final test =
        MedicalTestDefinition.fromMap(testSnapshot.id, testSnapshot.data()!);
    final range = await _fetchByTestId(
      _referenceRangesCollection,
      testId,
      ReferenceRange.fromMap,
    );
    final threshold = await _fetchByTestId(
      _criticalThresholdsCollection,
      testId,
      CriticalThreshold.fromMap,
    );
    final instruction = await _fetchByTestId(
      _preTestInstructionsCollection,
      testId,
      PreTestInstruction.fromMap,
    );
    final restriction = await _fetchByTestId(
      _restrictionsCollection,
      testId,
      TestRestriction.fromMap,
    );
    final explanation = await _fetchByTestId(
      _simpleExplanationsCollection,
      testId,
      SimpleExplanation.fromMap,
    );
    final recommendation = await _fetchByTestId(
      _recommendationsCollection,
      testId,
      LifestyleRecommendation.fromMap,
    );

    final reference = MedicalTestReference(
      test: test,
      referenceRange: range ??
          ReferenceRange(
            id: '${testId}_adult_general',
            testId: testId,
            audience: 'adult_general',
            low: null,
            high: null,
            normalText: '',
            unit: test.unit,
          ),
      criticalThreshold: threshold ??
          CriticalThreshold(
            id: '${testId}_critical',
            testId: testId,
            criticalLow: null,
            criticalHigh: null,
            alertMessage: '',
            unit: test.unit,
          ),
      preTestInstruction: instruction ??
          PreTestInstruction(
            id: '${testId}_instructions',
            testId: testId,
            fastingRequired: test.fastingRequired,
            fastingDurationHours: test.fastingDurationHours,
            sampleType: test.sampleType,
            instructions: const <String>[],
          ),
      restriction: restriction ??
          TestRestriction(
            id: '${testId}_restrictions',
            testId: testId,
            foodRestrictions: const <String>[],
            medicationRestrictions: const <String>[],
            otherRestrictions: const <String>[],
          ),
      simpleExplanation: explanation ??
          SimpleExplanation(
            id: '${testId}_simple_explanations',
            testId: testId,
            lowExplanation: '',
            highExplanation: '',
            generalExplanation: _buildGeneralExplanation(test.name),
            disclaimer: _medicalDisclaimer,
          ),
      lifestyleRecommendation: recommendation ??
          LifestyleRecommendation(
            id: '${testId}_lifestyle',
            testId: testId,
            dietAdvice: const <String>[],
            physicalActivityAdvice: const <String>[],
            generalLifestyleAdvice: const <String>[],
            disclaimer: _wellnessDisclaimer,
          ),
    );

    return LabExpertTestDraft.fromReference(reference);
  }

  Future<String> saveMedicalTest({
    required AppUser actor,
    required LabExpertTestDraft draft,
  }) async {
    if (!isAvailable) {
      throw const LabExpertRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    final isNew = draft.id == null || draft.id!.trim().isEmpty;
    final testId = isNew ? _slugify(draft.name) : draft.id!.trim();
    final testRef = _firestore.collection(_medicalTestsCollection).doc(testId);

    if (isNew) {
      final existing = await testRef.get();
      if (existing.exists) {
        throw const LabExpertRepositoryException(
          'A medical test with this name already exists.',
        );
      }
    }

    final shortName = _buildShortName(draft.name);
    final batch = _firestore.batch();
    final timestamp = FieldValue.serverTimestamp();

    batch.set(
      testRef,
      {
        'name': draft.name,
        'shortName': shortName,
        'category': draft.category,
        'sampleType': draft.sampleType,
        'fastingRequired': draft.fastingRequired,
        'fastingDurationHours': draft.fastingHours,
        'unit': draft.unit,
        'searchKeywords': _buildSearchKeywords(
          name: draft.name,
          shortName: shortName,
          category: draft.category,
        ),
        'active': draft.active,
        'disclaimer': _medicalDisclaimer,
        'updatedAt': timestamp,
        if (isNew) 'createdAt': timestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _firestore
          .collection(_referenceRangesCollection)
          .doc('${testId}_adult_general'),
      {
        'testId': testId,
        'audience': 'adult_general',
        'low': draft.isPanelTest ? null : draft.normalMin,
        'high': draft.isPanelTest ? null : draft.normalMax,
        'normalText': _buildNormalText(draft),
        'unit': draft.unit,
        'updatedAt': timestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _firestore
          .collection(_criticalThresholdsCollection)
          .doc('${testId}_critical'),
      {
        'testId': testId,
        'criticalLow': draft.isPanelTest ? null : draft.criticalLow,
        'criticalHigh': draft.isPanelTest ? null : draft.criticalHigh,
        'alertMessage': _buildAlertMessage(draft),
        'unit': draft.unit,
        'updatedAt': timestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _firestore
          .collection(_preTestInstructionsCollection)
          .doc('${testId}_instructions'),
      {
        'testId': testId,
        'fastingRequired': draft.fastingRequired,
        'fastingDurationHours': draft.fastingHours,
        'sampleType': draft.sampleType,
        'instructions': draft.preparationInstructions,
        'updatedAt': timestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _firestore.collection(_restrictionsCollection).doc('${testId}_restrictions'),
      {
        'testId': testId,
        'foodRestrictions': draft.foodRestrictions,
        'medicationRestrictions': draft.medicationRestrictions,
        'otherRestrictions': draft.otherRestrictions,
        'updatedAt': timestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _firestore
          .collection(_simpleExplanationsCollection)
          .doc('${testId}_simple_explanations'),
      {
        'testId': testId,
        'lowExplanation': draft.lowExplanation,
        'highExplanation': draft.highExplanation,
        'generalExplanation': _buildGeneralExplanation(draft.name),
        'disclaimer': _medicalDisclaimer,
        'updatedAt': timestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _firestore
          .collection(_recommendationsCollection)
          .doc('${testId}_lifestyle'),
      {
        'testId': testId,
        'dietAdvice': draft.dietAdvice,
        'physicalActivityAdvice': draft.physicalActivityAdvice,
        'generalLifestyleAdvice': draft.generalLifestyleAdvice,
        'disclaimer': _wellnessDisclaimer,
        'updatedAt': timestamp,
      },
      SetOptions(merge: true),
    );

    await batch.commit();

    await _writeLog(
      userId: actor.id,
      actorName: actor.displayName,
      action: isNew ? 'medical_test_added' : 'medical_test_updated',
      testId: testId,
      details: isNew
          ? 'Added medical test ${draft.name}.'
          : 'Updated medical test ${draft.name}.',
    );

    debugPrint(
      'LabExpertRepository: saved medical test $testId (new=$isNew, active=${draft.active})',
    );

    return testId;
  }

  Future<void> setMedicalTestActive({
    required AppUser actor,
    required MedicalTestDefinition test,
    required bool isActive,
  }) async {
    if (!isAvailable) {
      throw const LabExpertRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    final testRef = _firestore.collection(_medicalTestsCollection).doc(test.id);
    final snapshot = await testRef.get();
    final existingData = snapshot.data();
    final updatedFields = <String, dynamic>{
      'active': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final needsRepair = !_hasCompleteMedicalTestData(existingData);

    debugPrint(
      'LabExpertRepository: toggling medical test active state '
      '(testId=${test.id}, oldActive=${test.active}, newActive=$isActive, '
      'updatedFields=${needsRepair ? 'active, updatedAt, repairFields' : 'active, updatedAt'}).',
    );

    if (snapshot.exists && !needsRepair) {
      await testRef.update(updatedFields);
    } else {
      await testRef.set(
        {
          ..._buildMedicalTestPayload(test),
          ...updatedFields,
          if (!snapshot.exists) 'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    await _writeLog(
      userId: actor.id,
      actorName: actor.displayName,
      action: isActive ? 'medical_test_activated' : 'medical_test_deactivated',
      testId: test.id,
      details:
          '${isActive ? 'Activated' : 'Deactivated'} medical test ${test.name}.',
    );

    debugPrint(
      'LabExpertRepository: medical test status updated successfully '
      '(testId=${test.id}, oldActive=${test.active}, newActive=$isActive).',
    );
  }

  Future<T?> _fetchByTestId<T>(
    String collection,
    String testId,
    T Function(String id, Map<String, dynamic> map) factory,
  ) async {
    final snapshot = await _firestore
        .collection(collection)
        .where('testId', isEqualTo: testId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    final doc = snapshot.docs.first;
    return factory(doc.id, doc.data());
  }

  Future<void> _writeLog({
    required String userId,
    required String actorName,
    required String action,
    required String testId,
    required String details,
  }) async {
    try {
      await _firestore.collection(_logsCollection).add({
        'userId': userId,
        'testId': testId,
        'action': action,
        'actorName': actorName,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('LabExpertRepository: failed to write log entry: $error');
    }
  }

  List<String> _buildSearchKeywords({
    required String name,
    required String shortName,
    required String category,
  }) {
    final words = <String>{
      name.toLowerCase(),
      shortName.toLowerCase(),
      category.toLowerCase(),
      ...name
          .toLowerCase()
          .split(RegExp(r'[^a-z0-9]+'))
          .where((part) => part.isNotEmpty),
    };

    return words.toList()..sort();
  }

  String _buildShortName(String name) {
    final pieces = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((piece) => piece.isNotEmpty)
        .toList();

    if (pieces.isEmpty) {
      return 'TEST';
    }

    if (pieces.length == 1) {
      final piece = pieces.first;
      return piece.length <= 8 ? piece.toUpperCase() : piece.substring(0, 8).toUpperCase();
    }

    final initials = pieces.map((piece) => piece[0].toUpperCase()).join();
    return initials.length <= 8 ? initials : initials.substring(0, 8);
  }

  String _buildNormalText(LabExpertTestDraft draft) {
    if (draft.isPanelTest) {
      return '${draft.name} is interpreted using multiple components.';
    }

    final low = draft.normalMin!;
    final high = draft.normalMax!;
    return '${_formatNumber(low)} to ${_formatNumber(high)}';
  }

  String _buildAlertMessage(LabExpertTestDraft draft) {
    if (draft.isPanelTest) {
      return '${draft.name} requires review of individual components for critical alerts.';
    }

    return 'This ${draft.name} value may need urgent clinical review.';
  }

  String _buildGeneralExplanation(String testName) {
    return '$testName is reviewed against stored reference ranges for educational support only.';
  }

  Map<String, dynamic> _buildMedicalTestPayload(MedicalTestDefinition test) {
    return <String, dynamic>{
      'name': test.name,
      'shortName': test.shortName,
      'category': test.category,
      'sampleType': test.sampleType,
      'fastingRequired': test.fastingRequired,
      'fastingDurationHours': test.fastingDurationHours,
      'unit': test.unit,
      'searchKeywords': test.searchKeywords,
      'active': test.active,
      'disclaimer': test.disclaimer,
    };
  }

  bool _hasCompleteMedicalTestData(Map<String, dynamic>? data) {
    if (data == null) {
      return false;
    }

    final name = (data['name'] as String?)?.trim() ?? '';
    final shortName = (data['shortName'] as String?)?.trim() ?? '';
    final sampleType = (data['sampleType'] as String?)?.trim() ?? '';
    final unit = (data['unit'] as String?)?.trim() ?? '';

    return name.isNotEmpty &&
        shortName.isNotEmpty &&
        sampleType.isNotEmpty &&
        unit.isNotEmpty;
  }

  String _slugify(String value) {
    final slug = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

    if (slug.isEmpty) {
      throw const LabExpertRepositoryException(
        'The medical test name could not be converted into a valid identifier.',
      );
    }

    return slug;
  }

  String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }
}

class LabExpertRepositoryException implements Exception {
  const LabExpertRepositoryException(this.message);

  final String message;
}

const _medicalDisclaimer = 'Educational information only. Not a diagnosis.';
const _wellnessDisclaimer =
    'General wellness guidance only. Not a diagnosis or treatment plan.';
