import 'package:flutter/foundation.dart';

import '../../domain/entities/medical_test_catalog.dart';
import '../../domain/entities/medical_test_definition.dart';
import '../../domain/entities/medical_test_reference.dart';
import '../../domain/repositories/medical_reference_repository.dart';
import '../services/medical_reference_firestore_service.dart';
import '../services/medical_reference_local_service.dart';

class FirestoreMedicalReferenceRepository
    implements MedicalReferenceRepository {
  const FirestoreMedicalReferenceRepository({
    required this.firestoreService,
    required this.localService,
  });

  final MedicalReferenceFirestoreService firestoreService;
  final MedicalReferenceLocalService localService;

  @override
  Future<List<MedicalTestDefinition>> fetchMedicalTests({
    bool includeInactive = false,
  }) async {
    final catalog = await fetchMedicalTestsCatalog(
      includeInactive: includeInactive,
    );
    return catalog.tests;
  }

  @override
  Future<MedicalTestCatalog> fetchMedicalTestsCatalog({
    bool includeInactive = false,
  }) async {
    final mergedById = <String, MedicalTestDefinition>{};
    var firestoreCount = 0;

    final localTests = await localService.fetchMedicalTests();
    for (final test in localTests) {
      mergedById[test.id] = test;
    }

    try {
      final firestoreTests = await firestoreService.fetchMedicalTests(
        activeOnly: !includeInactive,
      );
      firestoreCount = firestoreTests.length;
      for (final test in firestoreTests) {
        final existing = mergedById[test.id];
        mergedById[test.id] = existing == null
            ? test
            : _mergeCatalogTest(
                localTest: existing,
                firestoreTest: test,
              );
      }
    } catch (error) {
      debugPrint(
        'FirestoreMedicalReferenceRepository: Firestore fetch failed, using local fallback. '
        'error=$error',
      );
    }

    final mergedTests = mergedById.values
        .where((test) => includeInactive || test.active)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    final source = _resolveSource(
      firestoreCount: firestoreCount,
      localCount: localTests.length,
      mergedCount: mergedTests.length,
    );
    debugPrint(
      'FirestoreMedicalReferenceRepository: loaded ${mergedTests.length} tests '
      '(includeInactive=$includeInactive, source=$source, firestoreCount=$firestoreCount, '
      'localCount=${localTests.length}).',
    );

    return MedicalTestCatalog(
      tests: mergedTests,
      source: source,
      firestoreCount: firestoreCount,
      localCount: localTests.length,
    );
  }

  @override
  Future<MedicalTestReference?> fetchMedicalTestReference(String testId) async {
    final localBundle = await localService.fetchReferenceBundle(testId);

    try {
      final test = await firestoreService.fetchMedicalTest(testId);
      final range = await firestoreService.fetchReferenceRange(testId);
      final threshold = await firestoreService.fetchCriticalThreshold(testId);
      final instruction = await firestoreService.fetchPreTestInstruction(testId);
      final restriction = await firestoreService.fetchRestriction(testId);
      final explanation = await firestoreService.fetchSimpleExplanation(testId);
      final recommendation =
          await firestoreService.fetchLifestyleRecommendation(testId);

      final resolvedTest = switch ((test, localBundle?.test)) {
        (final remote?, final local?) => _mergeCatalogTest(
            localTest: local,
            firestoreTest: remote,
          ),
        (final remote?, null) => remote,
        (null, final local?) => local,
        _ => null,
      };
      final resolvedRange = range ?? localBundle?.referenceRange;
      final resolvedThreshold = threshold ?? localBundle?.criticalThreshold;
      final resolvedInstruction = instruction ?? localBundle?.preTestInstruction;
      final resolvedRestriction = restriction ?? localBundle?.restriction;
      final resolvedExplanation = explanation ?? localBundle?.simpleExplanation;
      final resolvedRecommendation =
          recommendation ?? localBundle?.lifestyleRecommendation;

      if (resolvedTest != null &&
          resolvedRange != null &&
          resolvedThreshold != null &&
          resolvedInstruction != null &&
          resolvedRestriction != null &&
          resolvedExplanation != null &&
          resolvedRecommendation != null) {
        return MedicalTestReference(
          test: resolvedTest,
          referenceRange: resolvedRange,
          criticalThreshold: resolvedThreshold,
          preTestInstruction: resolvedInstruction,
          restriction: resolvedRestriction,
          simpleExplanation: resolvedExplanation,
          lifestyleRecommendation: resolvedRecommendation,
        );
      }
    } catch (_) {
      // Fall back to the local seed dataset if Firestore is not ready yet.
    }

    if (localBundle == null) {
      return null;
    }

    return MedicalTestReference(
      test: localBundle.test,
      referenceRange: localBundle.referenceRange,
      criticalThreshold: localBundle.criticalThreshold,
      preTestInstruction: localBundle.preTestInstruction,
      restriction: localBundle.restriction,
      simpleExplanation: localBundle.simpleExplanation,
      lifestyleRecommendation: localBundle.lifestyleRecommendation,
    );
  }

  MedicalTestCatalogSource _resolveSource({
    required int firestoreCount,
    required int localCount,
    required int mergedCount,
  }) {
    if (mergedCount == 0) {
      return MedicalTestCatalogSource.empty;
    }
    if (firestoreCount > 0 && localCount > 0) {
      return MedicalTestCatalogSource.merged;
    }
    if (firestoreCount > 0) {
      return MedicalTestCatalogSource.firestore;
    }
    return MedicalTestCatalogSource.localFallback;
  }

  MedicalTestDefinition _mergeCatalogTest({
    required MedicalTestDefinition localTest,
    required MedicalTestDefinition firestoreTest,
  }) {
    if (_isSparseFirestoreOverride(firestoreTest)) {
      debugPrint(
        'FirestoreMedicalReferenceRepository: preserving local test details for ${localTest.id} '
        'because the Firestore document only contains status metadata.',
      );
      return localTest.copyWith(active: firestoreTest.active);
    }

    return firestoreTest;
  }

  bool _isSparseFirestoreOverride(MedicalTestDefinition test) {
    return test.name == 'Unknown Test' &&
        test.shortName.isEmpty &&
        test.sampleType == 'Unknown' &&
        test.unit.isEmpty;
  }
}
