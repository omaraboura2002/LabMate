import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/auth_controller.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../dashboard/data/dashboard_data.dart';
import '../../../dashboard/models/lab_test.dart';
import '../../domain/entities/interpreted_test_result.dart';
import '../../domain/entities/medical_test_reference.dart';

final patientLabResultsRepositoryProvider =
    Provider<PatientLabResultsRepository>((ref) {
  return PatientLabResultsRepository();
});

final patientLabResultsProvider =
    StreamProvider.autoDispose<List<LabTest>>((ref) {
  final repository = ref.watch(patientLabResultsRepositoryProvider);
  final user = ref.watch(authControllerProvider).user;
  return repository.watchResults(user);
});

class PatientLabResultsRepository {
  static const _collectionPath = 'lab_results';

  Stream<List<LabTest>> watchResults(AppUser? user) {
    if (user == null) {
      return const Stream<List<LabTest>>.empty();
    }

    if (_shouldUseSampleHistory(user)) {
      debugPrint(
        'PatientLabResultsRepository: using sample history for explicit guest/demo account '
        '(appUserId=${user.id}, identifier=${user.identifier}).',
      );
      return Stream.value(labTests);
    }

    if (Firebase.apps.isEmpty) {
      debugPrint(
        'PatientLabResultsRepository: Firebase is not initialized, returning empty history '
        'for real user ${user.id}.',
      );
      return Stream.value(const <LabTest>[]);
    }

    final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser;
    if (firebaseUser == null || firebaseUser.uid != user.id) {
      debugPrint(
        'PatientLabResultsRepository: FirebaseAuth current user is unavailable or mismatched '
        '(firebaseUid=${firebaseUser?.uid}, appUserId=${user.id}), returning empty history.',
      );
      return Stream.value(const <LabTest>[]);
    }

    final query = FirebaseFirestore.instance
        .collection(_collectionPath)
        .where('userId', isEqualTo: user.id);

    return Stream<List<LabTest>>.multi((controller) {
      final subscription = query.snapshots().listen(
        (snapshot) {
          final results = snapshot.docs
              .map((doc) => LabTest.fromMap(doc.id, doc.data()))
              .toList();
          results.sort(_sortByCollectedAtDesc);
          controller.add(results);
        },
        onError: (error, stackTrace) {
          debugPrint(
            'PatientLabResultsRepository: Firestore history stream failed: $error',
          );
          controller.addError(error, stackTrace);
        },
      );

      controller.onCancel = subscription.cancel;
    });
  }

  bool _shouldUseSampleHistory(AppUser user) {
    if (user.isGuest) {
      return true;
    }

    return user.identifier.endsWith('@labmate.app') ||
        user.id.startsWith('patient_') ||
        user.id.startsWith('doctor_') ||
        user.id.startsWith('lab_') ||
        user.id.startsWith('admin_');
  }

  Future<void> saveResult({
    required AppUser user,
    required MedicalTestReference reference,
    required InterpretedTestResult interpretedResult,
  }) async {
    if (user.isGuest) {
      throw const PatientLabResultSaveException(
        'Guest mode cannot save lab results.',
      );
    }

    if (Firebase.apps.isEmpty) {
      throw const PatientLabResultSaveException(
        'Firebase is not configured for result persistence.',
      );
    }

    final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser;
    debugPrint(
      'PatientLabResultsRepository: preparing save '
      '(firebaseUid=${firebaseUser?.uid}, appUserId=${user.id}, path=$_collectionPath).',
    );

    if (firebaseUser == null) {
      throw const PatientLabResultSaveException(
        'No Firebase user is signed in. Please log in again.',
      );
    }

    if (firebaseUser.uid != user.id) {
      throw PatientLabResultSaveException(
        'Signed-in Firebase user does not match the app session '
        '(firebaseUid=${firebaseUser.uid}, appUserId=${user.id}).',
      );
    }

    final payload = <String, dynamic>{
      'userId': user.id,
      'testId': reference.test.id,
      'testName': reference.test.name,
      'shortName': reference.test.shortName,
      'category': reference.test.category,
      'value': interpretedResult.enteredValue,
      'unit': reference.test.unit,
      'status': interpretedResult.classification.name,
      'isCritical': interpretedResult.isCritical,
      'alertMessage': interpretedResult.alertMessage,
      'explanation': interpretedResult.explanation,
      'dietAdvice': interpretedResult.dietAdvice,
      'physicalActivityAdvice': interpretedResult.physicalActivityAdvice,
      'generalLifestyleAdvice': interpretedResult.generalLifestyleAdvice,
      'disclaimer': interpretedResult.disclaimer,
      'referenceLow': reference.referenceRange.low,
      'referenceHigh': reference.referenceRange.high,
      'sampleType': reference.test.sampleType,
      'fastingRequired': reference.preTestInstruction.fastingRequired,
      'fastingDurationHours':
          reference.preTestInstruction.fastingDurationHours,
      'preparationInstructions': reference.preTestInstruction.instructions,
      'foodRestrictions': reference.restriction.foodRestrictions,
      'medicationRestrictions': reference.restriction.medicationRestrictions,
      'otherRestrictions': reference.restriction.otherRestrictions,
      'collectedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'source': 'manual_interpretation',
    };

    debugPrint(
      'PatientLabResultsRepository: writing payload to $_collectionPath: $payload',
    );

    try {
      final docRef = await FirebaseFirestore.instance
          .collection(_collectionPath)
          .add(payload);
      debugPrint(
        'PatientLabResultsRepository: Firestore save succeeded '
        '(path=$_collectionPath, docId=${docRef.id}).',
      );
    } on FirebaseException catch (error) {
      debugPrint(
        'PatientLabResultsRepository: Firestore save failed '
        '(code=${error.code}, message=${error.message}).',
      );
      throw PatientLabResultSaveException(
        error.message ?? 'Firestore save failed with code "${error.code}".',
      );
    } catch (error) {
      debugPrint(
        'PatientLabResultsRepository: unexpected save failure: $error',
      );
      throw PatientLabResultSaveException(error.toString());
    }
  }

  int _sortByCollectedAtDesc(LabTest a, LabTest b) {
    final left = a.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final right = b.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return right.compareTo(left);
  }
}

class PatientLabResultSaveException implements Exception {
  const PatientLabResultSaveException(this.message);

  final String message;
}
