import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/models/lab_test.dart';
import '../data/models/doctor_patient.dart';
import '../data/repositories/doctor_repository.dart';

final doctorRepositoryProvider = Provider<DoctorRepository>((ref) {
  return DoctorRepository();
});

final doctorPatientsProvider =
    StreamProvider.autoDispose<List<DoctorPatient>>((ref) {
  return ref.watch(doctorRepositoryProvider).watchPatients();
});

final doctorPatientResultsProvider =
    StreamProvider.autoDispose.family<List<LabTest>, String>((ref, patientId) {
  return ref.watch(doctorRepositoryProvider).watchPatientResults(patientId);
});
