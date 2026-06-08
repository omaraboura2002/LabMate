import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../dashboard/models/lab_test.dart';
import '../models/doctor_patient.dart';

class DoctorRepository {
  static const _usersCollection = 'users';
  static const _labResultsCollection = 'lab_results';
  static const _logsCollection = 'logs';

  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Stream<List<DoctorPatient>> watchPatients() {
    if (!isAvailable) {
      return Stream.error(
        const DoctorRepositoryException(
          'Firebase is not available on this platform.',
        ),
      );
    }

    return _firestore.collection(_usersCollection).snapshots().map((snapshot) {
      final patients = snapshot.docs
          .where((doc) => _isPatientRole(doc.data()['role'] as String?))
          .map((doc) => DoctorPatient.fromMap(doc.id, doc.data()))
          .toList();
      patients.sort(
        (left, right) => left.displayName
            .toLowerCase()
            .compareTo(right.displayName.toLowerCase()),
      );
      return patients;
    });
  }

  Stream<List<LabTest>> watchPatientResults(String patientId) {
    if (!isAvailable) {
      return Stream.error(
        const DoctorRepositoryException(
          'Firebase is not available on this platform.',
        ),
      );
    }

    final query = _firestore
        .collection(_labResultsCollection)
        .where('userId', isEqualTo: patientId);

    return query.snapshots().map((snapshot) {
      final results = snapshot.docs
          .map((doc) => LabTest.fromMap(doc.id, doc.data()))
          .toList();
      results.sort((left, right) {
        final leftDate =
            left.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightDate =
            right.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return rightDate.compareTo(leftDate);
      });
      return results;
    });
  }

  Future<void> logPatientSummaryViewed({
    required String doctorId,
    required String doctorName,
    required String patientId,
    required String patientName,
  }) async {
    if (!isAvailable) {
      return;
    }

    try {
      await _firestore.collection(_logsCollection).add({
        'doctorId': doctorId,
        'patientId': patientId,
        'action': 'doctor_viewed_patient_summary',
        'actorName': doctorName,
        'details': 'Viewed patient summary for $patientName.',
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint(
        'DoctorRepository: logged doctor_viewed_patient_summary '
        '(doctorId=$doctorId, patientId=$patientId).',
      );
    } catch (error) {
      debugPrint('DoctorRepository: failed to write view log: $error');
    }
  }

  bool _isPatientRole(String? value) {
    return value == null || value == 'patient';
  }
}

class DoctorRepositoryException implements Exception {
  const DoctorRepositoryException(this.message);

  final String message;
}
