import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lab_test.dart';
import '../../medical_tests/data/repositories/patient_lab_results_repository.dart';

final AutoDisposeStreamProvider<List<LabTest>> labHistoryProvider =
    patientLabResultsProvider;
