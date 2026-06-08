import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/critical_threshold.dart';
import '../../domain/entities/lifestyle_recommendation.dart';
import '../../domain/entities/medical_test_definition.dart';
import '../../domain/entities/pre_test_instruction.dart';
import '../../domain/entities/reference_range.dart';
import '../../domain/entities/simple_explanation.dart';
import '../../domain/entities/test_restriction.dart';

class MedicalReferenceFirestoreService {
  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<List<MedicalTestDefinition>> fetchMedicalTests({
    bool activeOnly = true,
  }) async {
    if (!isAvailable) {
      debugPrint(
        'MedicalReferenceFirestoreService: Firebase unavailable, returning no Firestore tests.',
      );
      return const [];
    }

    Query<Map<String, dynamic>> query = _firestore.collection('medical_tests');
    if (activeOnly) {
      query = query.where('active', isEqualTo: true);
    }

    final snapshot = await query.get();
    debugPrint(
      'MedicalReferenceFirestoreService: fetched ${snapshot.docs.length} Firestore tests '
      '(activeOnly=$activeOnly).',
    );

    return snapshot.docs
        .map((doc) => MedicalTestDefinition.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<MedicalTestDefinition?> fetchMedicalTest(String testId) async {
    if (!isAvailable) {
      return null;
    }
    final snapshot = await _firestore.collection('medical_tests').doc(testId).get();
    if (!snapshot.exists) {
      return null;
    }
    return MedicalTestDefinition.fromMap(snapshot.id, snapshot.data()!);
  }

  Future<ReferenceRange?> fetchReferenceRange(String testId) async {
    return _fetchByTestId(
      'reference_ranges',
      testId,
      ReferenceRange.fromMap,
    );
  }

  Future<CriticalThreshold?> fetchCriticalThreshold(String testId) async {
    return _fetchByTestId(
      'critical_thresholds',
      testId,
      CriticalThreshold.fromMap,
    );
  }

  Future<PreTestInstruction?> fetchPreTestInstruction(String testId) async {
    return _fetchByTestId(
      'pre_test_instructions',
      testId,
      PreTestInstruction.fromMap,
    );
  }

  Future<TestRestriction?> fetchRestriction(String testId) async {
    return _fetchByTestId(
      'restrictions',
      testId,
      TestRestriction.fromMap,
    );
  }

  Future<SimpleExplanation?> fetchSimpleExplanation(String testId) async {
    return _fetchByTestId(
      'simple_explanations',
      testId,
      SimpleExplanation.fromMap,
    );
  }

  Future<LifestyleRecommendation?> fetchLifestyleRecommendation(
    String testId,
  ) async {
    return _fetchByTestId(
      'lifestyle_recommendations',
      testId,
      LifestyleRecommendation.fromMap,
    );
  }

  Future<T?> _fetchByTestId<T>(
    String collection,
    String testId,
    T Function(String id, Map<String, dynamic> map) factory,
  ) async {
    if (!isAvailable) {
      return null;
    }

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
}
