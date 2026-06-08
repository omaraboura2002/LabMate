import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/health_metric.dart';
import '../models/lab_test.dart';

final patientInsightsServiceProvider =
    Provider<PatientInsightsService>((ref) {
  return const PatientInsightsService();
});

enum PatientStatusLevel {
  noData,
  good,
  moderate,
  critical,
}

class PatientStatusInsight {
  const PatientStatusInsight({
    required this.level,
    required this.latestPerTest,
  });

  final PatientStatusLevel level;
  final List<LabTest> latestPerTest;

  bool get hasData => latestPerTest.isNotEmpty;
  bool get hasCritical => latestPerTest.any((result) => result.isCritical);
  bool get hasAbnormal => latestPerTest.any(
        (result) => result.status.toLowerCase() != 'normal',
      );

  Color get color {
    switch (level) {
      case PatientStatusLevel.good:
        return Colors.green;
      case PatientStatusLevel.moderate:
        return Colors.orange;
      case PatientStatusLevel.critical:
        return Colors.red;
      case PatientStatusLevel.noData:
        return Colors.blueGrey;
    }
  }

  IconData get icon {
    switch (level) {
      case PatientStatusLevel.good:
        return Icons.favorite;
      case PatientStatusLevel.moderate:
        return Icons.health_and_safety_outlined;
      case PatientStatusLevel.critical:
        return Icons.warning_amber_rounded;
      case PatientStatusLevel.noData:
        return Icons.inbox_outlined;
    }
  }
}

class TrendSeries {
  const TrendSeries({
    required this.testId,
    required this.testName,
    required this.results,
  });

  final String testId;
  final String testName;
  final List<LabTest> results;
}

class LatestResultInsight {
  const LatestResultInsight({
    required this.latestResult,
    required this.recommendations,
  });

  final LabTest latestResult;
  final List<String> recommendations;
}

class PatientInsightsService {
  const PatientInsightsService();

  PatientStatusInsight buildStatus(List<LabTest> results) {
    final latestPerTest = latestResultsPerTest(results);
    if (latestPerTest.isEmpty) {
      return const PatientStatusInsight(
        level: PatientStatusLevel.noData,
        latestPerTest: <LabTest>[],
      );
    }

    if (latestPerTest.any((result) => result.isCritical)) {
      return PatientStatusInsight(
        level: PatientStatusLevel.critical,
        latestPerTest: latestPerTest,
      );
    }

    if (latestPerTest.any((result) => result.status.toLowerCase() != 'normal')) {
      return PatientStatusInsight(
        level: PatientStatusLevel.moderate,
        latestPerTest: latestPerTest,
      );
    }

    return PatientStatusInsight(
      level: PatientStatusLevel.good,
      latestPerTest: latestPerTest,
    );
  }

  List<LabTest> latestResultsPerTest(List<LabTest> results, {int? limit}) {
    final latestByTest = <String, LabTest>{};
    for (final result in sortedByNewest(results)) {
      latestByTest.putIfAbsent(result.testId, () => result);
    }

    final latest = latestByTest.values.toList()
      ..sort((left, right) {
        final leftDate =
            left.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightDate =
            right.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return rightDate.compareTo(leftDate);
      });

    if (limit != null && latest.length > limit) {
      return latest.take(limit).toList(growable: false);
    }

    return latest;
  }

  List<LabTest> sortedByNewest(List<LabTest> results) {
    final copy = [...results];
    copy.sort((left, right) {
      final leftDate =
          left.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final rightDate =
          right.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return rightDate.compareTo(leftDate);
    });
    return copy;
  }

  List<HealthMetric> buildMetrics(List<LabTest> results, {int limit = 4}) {
    final latestNumeric = latestResultsPerTest(results)
        .where((result) => result.value != null)
        .take(limit)
        .map(
          (result) => HealthMetric(
            label: result.name,
            value: '${result.value} ${result.unit}'.trim(),
          ),
        )
        .toList(growable: false);

    return latestNumeric;
  }

  TrendSeries? buildTrendSeries(List<LabTest> results) {
    final grouped = <String, List<LabTest>>{};
    for (final result in results) {
      if (result.value == null) {
        continue;
      }
      grouped.putIfAbsent(result.testId, () => []).add(result);
    }

    grouped.removeWhere((_, values) => values.length < 2);
    if (grouped.isEmpty) {
      return null;
    }

    final sortedCandidates = grouped.values.toList()
      ..sort((left, right) {
        final rightLatest =
            right.map((item) => item.collectedAt).whereType<DateTime>().fold(
                  DateTime.fromMillisecondsSinceEpoch(0),
                  (current, item) => item.isAfter(current) ? item : current,
                );
        final leftLatest =
            left.map((item) => item.collectedAt).whereType<DateTime>().fold(
                  DateTime.fromMillisecondsSinceEpoch(0),
                  (current, item) => item.isAfter(current) ? item : current,
                );
        return rightLatest.compareTo(leftLatest);
      });

    final selected = [...sortedCandidates.first]
      ..sort((left, right) {
        final leftDate =
            left.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightDate =
            right.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return leftDate.compareTo(rightDate);
      });

    return TrendSeries(
      testId: selected.first.testId,
      testName: selected.first.name,
      results: selected,
    );
  }

  LatestResultInsight? latestResultInsight(List<LabTest> results) {
    final sorted = sortedByNewest(results);
    if (sorted.isEmpty) {
      return null;
    }

    final latest = sorted.first;
    final recommendations = [
      ...latest.dietAdvice,
      ...latest.physicalActivityAdvice,
      ...latest.generalLifestyleAdvice,
    ].where((item) => item.trim().isNotEmpty).toList(growable: false);

    return LatestResultInsight(
      latestResult: latest,
      recommendations: recommendations,
    );
  }
}
