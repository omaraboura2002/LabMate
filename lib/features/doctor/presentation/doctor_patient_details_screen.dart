import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../dashboard/models/lab_test.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';
import '../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../shared/presentation/responsive/responsive_grid.dart';
import '../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../../shared/presentation/widgets/status_badge.dart';
import '../application/doctor_providers.dart';
import '../data/models/doctor_patient.dart';

class DoctorPatientDetailsScreen extends ConsumerStatefulWidget {
  const DoctorPatientDetailsScreen({
    super.key,
    required this.patientId,
    this.initialPatient,
  });

  final String patientId;
  final DoctorPatient? initialPatient;

  @override
  ConsumerState<DoctorPatientDetailsScreen> createState() =>
      _DoctorPatientDetailsScreenState();
}

class _DoctorPatientDetailsScreenState
    extends ConsumerState<DoctorPatientDetailsScreen> {
  String? _selectedComparisonTestId;
  bool _viewLogRequested = false;

  Future<void> _refreshData() async {
    ref.invalidate(doctorPatientsProvider);
    ref.invalidate(doctorPatientResultsProvider(widget.patientId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final currentUser = authState.user;

    if (currentUser == null) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.doctorPatientSummary)),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (currentUser.role != UserRole.doctor) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.doctorPatientSummary)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.doctorAccessDenied,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final patientsAsync = ref.watch(doctorPatientsProvider);
    final resultsAsync = ref.watch(doctorPatientResultsProvider(widget.patientId));

    return Directionality(
      textDirection: l10n.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.doctorPatientSummary),
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            IconButton(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              tooltip: l10n.refreshData,
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: ResponsiveContentWrapper(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: AppBreakpoints.pagePaddingFor(context),
              children: [
                if (authState.isLoading)
                  const LinearProgressIndicator(minHeight: 2),
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.visibility_outlined),
                    title: Text(l10n.doctorReadOnlyNotice),
                    subtitle: Text(l10n.noDiagnosis),
                  ),
                ),
                const SizedBox(height: 12),
                patientsAsync.when(
                  data: (patients) {
                    final patient = _resolvePatient(patients);
                    if (patient == null) {
                      return DashboardInfoCard(
                        icon: Icons.person_off_outlined,
                        message: l10n.doctorNoPatientsFound,
                      );
                    }

                    _logViewIfNeeded(currentUser: currentUser, patient: patient);

                    return resultsAsync.when(
                      data: (results) => _DoctorPatientDetailContent(
                        patient: patient,
                        results: results,
                        selectedComparisonTestId: _selectedComparisonTestId,
                        onComparisonTestChanged: (value) {
                          setState(() {
                            _selectedComparisonTestId = value;
                          });
                        },
                      ),
                      loading: () => const DashboardLoadingCard(),
                      error: (error, _) => DashboardInfoCard(
                        icon: Icons.error_outline,
                        message: error.toString(),
                      ),
                    );
                  },
                  loading: () => const DashboardLoadingCard(),
                  error: (error, _) => DashboardInfoCard(
                    icon: Icons.error_outline,
                    message: error.toString(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  DoctorPatient? _resolvePatient(List<DoctorPatient> patients) {
    if (widget.initialPatient != null) {
      for (final patient in patients) {
        if (patient.id == widget.initialPatient!.id) {
          return patient;
        }
      }
      return widget.initialPatient;
    }

    for (final patient in patients) {
      if (patient.id == widget.patientId) {
        return patient;
      }
    }
    return null;
  }

  void _logViewIfNeeded({
    required AppUser currentUser,
    required DoctorPatient patient,
  }) {
    if (_viewLogRequested) {
      return;
    }
    _viewLogRequested = true;
    Future<void>.microtask(() {
      ref.read(doctorRepositoryProvider).logPatientSummaryViewed(
            doctorId: currentUser.id,
            doctorName: currentUser.displayName,
            patientId: patient.id,
            patientName: patient.displayName,
          );
    });
  }
}

class _DoctorPatientDetailContent extends StatelessWidget {
  const _DoctorPatientDetailContent({
    required this.patient,
    required this.results,
    required this.selectedComparisonTestId,
    required this.onComparisonTestChanged,
  });

  final DoctorPatient patient;
  final List<LabTest> results;
  final String? selectedComparisonTestId;
  final ValueChanged<String?> onComparisonTestChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latestResults = results.take(4).toList();
    final abnormalResults = results
        .where((result) => result.status.toLowerCase() != 'normal')
        .toList();
    final criticalResults = results.where((result) => result.isCritical).toList();
    final comparisonGroups = _groupComparableResults(results);
    final effectiveSelectedTestId =
        comparisonGroups.containsKey(selectedComparisonTestId)
            ? selectedComparisonTestId
            : comparisonGroups.keys.isNotEmpty
                ? comparisonGroups.keys.first
                : null;
    final selectedGroup = effectiveSelectedTestId == null
        ? null
        : comparisonGroups[effectiveSelectedTestId];
    final preparationHistory = results
        .where((result) => _hasPreparationHistory(result))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PatientSummaryCard(
          patient: patient,
          results: results,
        ),
        const SizedBox(height: 12),
        ResponsiveGrid(
          minItemWidth: 180,
          maxColumns: 4,
          spacing: 12,
          mainAxisExtent: 138,
          children: [
            _SummaryMetricCard(
              title: l10n.doctorTotalResults,
              value: results.length.toString(),
              icon: Icons.biotech_outlined,
            ),
            _SummaryMetricCard(
              title: l10n.doctorAbnormalCount,
              value: abnormalResults.length.toString(),
              icon: Icons.monitor_heart_outlined,
              highlight: abnormalResults.isNotEmpty,
            ),
            _SummaryMetricCard(
              title: l10n.doctorCriticalCount,
              value: criticalResults.length.toString(),
              icon: Icons.warning_amber_outlined,
              highlight: criticalResults.isNotEmpty,
            ),
            _SummaryMetricCard(
              title: l10n.doctorLatestCollection,
              value: results.isEmpty ? '-' : results.first.date,
              icon: Icons.schedule_outlined,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ResultSectionCard(
          title: l10n.doctorLatestResults,
          emptyMessage: l10n.doctorNoLatestResults,
          results: latestResults,
        ),
        const SizedBox(height: 12),
        _ResultSectionCard(
          title: l10n.doctorAbnormalResults,
          emptyMessage: l10n.doctorNoAbnormalResults,
          results: abnormalResults,
          emphasizeAbnormal: true,
        ),
        const SizedBox(height: 12),
        _ResultSectionCard(
          title: l10n.doctorCriticalResultsTitle,
          emptyMessage: l10n.doctorNoCriticalResults,
          results: criticalResults,
          emphasizeCritical: true,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.compareResults,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                if (comparisonGroups.isEmpty)
                  Text(l10n.doctorNoTrendData)
                else ...[
                  DropdownButtonFormField<String>(
                    value: effectiveSelectedTestId,
                    decoration: InputDecoration(
                      labelText: l10n.selectTestForComparison,
                    ),
                    items: comparisonGroups.entries
                        .map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(
                              entry.value.first.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: onComparisonTestChanged,
                  ),
                  if (selectedGroup != null) ...[
                    const SizedBox(height: 16),
                    _ComparisonSummary(results: selectedGroup),
                    const SizedBox(height: 16),
                    _TrendChartCard(results: selectedGroup),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _PreparationHistoryCard(
          results: preparationHistory,
        ),
        const SizedBox(height: 12),
        _ResultSectionCard(
          title: l10n.doctorFullHistory,
          emptyMessage: l10n.doctorNoPatientHistory,
          results: results,
        ),
      ],
    );
  }

  Map<String, List<LabTest>> _groupComparableResults(List<LabTest> tests) {
    final grouped = <String, List<LabTest>>{};
    for (final test in tests) {
      if (test.value == null) {
        continue;
      }
      grouped.putIfAbsent(test.testId, () => []).add(test);
    }

    grouped.removeWhere((_, values) => values.length < 2);
    for (final values in grouped.values) {
      values.sort((a, b) {
        final left = a.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.collectedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
    }
    return grouped;
  }

  bool _hasPreparationHistory(LabTest result) {
    return result.fastingRequired != null ||
        (result.fastingDurationHours ?? 0) > 0 ||
        result.preparationInstructions.isNotEmpty ||
        result.foodRestrictions.isNotEmpty ||
        result.medicationRestrictions.isNotEmpty ||
        result.otherRestrictions.isNotEmpty ||
        result.sampleType.isNotEmpty;
  }
}

class _PatientSummaryCard extends StatelessWidget {
  const _PatientSummaryCard({
    required this.patient,
    required this.results,
  });

  final DoctorPatient patient;
  final List<LabTest> results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              patient.displayName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(patient.identifier),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                Chip(label: Text('${l10n.age}: ${patient.age}')),
                Chip(label: Text(l10n.genderLabel(patient.gender))),
                Chip(
                  label: Text(
                    results.isEmpty
                        ? '${l10n.doctorLatestCollection}: -'
                        : '${l10n.doctorLatestCollection}: ${results.first.date}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color =
        highlight ? Colors.redAccent : Theme.of(context).colorScheme.primary;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 220),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultSectionCard extends StatelessWidget {
  const _ResultSectionCard({
    required this.title,
    required this.emptyMessage,
    required this.results,
    this.emphasizeAbnormal = false,
    this.emphasizeCritical = false,
  });

  final String title;
  final String emptyMessage;
  final List<LabTest> results;
  final bool emphasizeAbnormal;
  final bool emphasizeCritical;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (results.isEmpty)
              Text(emptyMessage)
            else
              ...results.map(
                (result) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DoctorHistoryTile(
                    test: result,
                    emphasizeAbnormal: emphasizeAbnormal,
                    emphasizeCritical: emphasizeCritical,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DoctorHistoryTile extends StatelessWidget {
  const _DoctorHistoryTile({
    required this.test,
    this.emphasizeAbnormal = false,
    this.emphasizeCritical = false,
  });

  final LabTest test;
  final bool emphasizeAbnormal;
  final bool emphasizeCritical;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = switch (test.status.toLowerCase()) {
      'low' => Colors.orange,
      'high' => Colors.redAccent,
      'normal' => Colors.green,
      _ => Colors.blueGrey,
    };

    final cardColor = emphasizeCritical && test.isCritical
        ? Colors.red.withOpacity(0.06)
        : emphasizeAbnormal && test.status.toLowerCase() != 'normal'
            ? Colors.orange.withOpacity(0.06)
            : null;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(Icons.biotech_outlined, color: color),
        ),
        title: Text(test.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.collectedOn}: ${test.date}'),
            if (test.value != null)
              Text('${l10n.resultValue}: ${test.value} ${test.unit}'),
            if (test.explanation.isNotEmpty) Text(test.explanation),
            if (test.isCritical)
              Text(
                l10n.criticalAlert,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        trailing: StatusBadge(
          label: test.status,
          color: color,
        ),
      ),
    );
  }
}

class _PreparationHistoryCard extends StatelessWidget {
  const _PreparationHistoryCard({required this.results});

  final List<LabTest> results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.doctorPreparationHistory,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (results.isEmpty)
              Text(l10n.doctorNoPreparationHistory)
            else
              ...results.map(
                (result) {
                  final fastingText = result.fastingRequired == true
                      ? '${result.fastingDurationHours ?? 0} ${l10n.hours}'
                      : l10n.notRequired;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${result.name} • ${result.date}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (result.sampleType.isNotEmpty)
                          Text('${l10n.sampleType}: ${result.sampleType}'),
                        if (result.fastingRequired != null)
                          Text(
                            '${l10n.fastingRequirement}: $fastingText',
                          ),
                        if (result.preparationInstructions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.preparationChecklist,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          ...result.preparationInstructions
                              .map((item) => Text('• $item')),
                        ],
                        if (result.foodRestrictions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.foodRestrictions,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          ...result.foodRestrictions.map((item) => Text('• $item')),
                        ],
                        if (result.medicationRestrictions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.medicationRestrictions,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          ...result.medicationRestrictions
                              .map((item) => Text('• $item')),
                        ],
                        if (result.otherRestrictions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.otherRestrictions,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          ...result.otherRestrictions.map((item) => Text('• $item')),
                        ],
                        const Divider(height: 20),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonSummary extends StatelessWidget {
  const _ComparisonSummary({required this.results});

  final List<LabTest> results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latest = results.first;
    final previous = results[1];
    final latestValue = latest.value ?? 0;
    final previousValue = previous.value ?? 0;
    final delta = latestValue - previousValue;
    final direction = delta == 0
        ? l10n.noChange
        : delta > 0
            ? l10n.increased
            : l10n.decreased;

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.latestVsPrevious,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.latestResult}: ${latestValue.toStringAsFixed(2)} ${latest.unit} (${latest.date})',
            ),
            Text(
              '${l10n.previousResult}: ${previousValue.toStringAsFixed(2)} ${previous.unit} (${previous.date})',
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.change}: ${delta.toStringAsFixed(2)} ${latest.unit} • $direction',
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendChartCard extends StatelessWidget {
  const _TrendChartCard({required this.results});

  final List<LabTest> results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chartResults = results.reversed.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.trendChart,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _TrendLinePainter(
                  values: chartResults
                      .map((item) => item.value ?? 0)
                      .toList(growable: false),
                  low: chartResults.first.referenceLow,
                  high: chartResults.first.referenceHigh,
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: Container(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: chartResults
                  .map(
                    (item) => Text(
                      '${item.date}: ${item.value} ${item.unit}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  const _TrendLinePainter({
    required this.values,
    required this.low,
    required this.high,
    required this.color,
  });

  final List<double> values;
  final double? low;
  final double? high;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }

    const horizontalPadding = 12.0;
    const verticalPadding = 16.0;
    final usableWidth = size.width - horizontalPadding * 2;
    final usableHeight = size.height - verticalPadding * 2;

    final minReference = [if (low != null) low!, ...values].reduce(math.min);
    final maxReference = [if (high != null) high!, ...values].reduce(math.max);
    final range = (maxReference - minReference).abs() < 0.001
        ? 1.0
        : maxReference - minReference;

    double toY(double value) {
      final normalized = (value - minReference) / range;
      return size.height - verticalPadding - (normalized * usableHeight);
    }

    if (low != null) {
      final lowPaint = Paint()
        ..color = Colors.orange.withOpacity(0.25)
        ..strokeWidth = 1.5;
      final lowY = toY(low!);
      canvas.drawLine(
        Offset(horizontalPadding, lowY),
        Offset(size.width - horizontalPadding, lowY),
        lowPaint,
      );
    }

    if (high != null) {
      final highPaint = Paint()
        ..color = Colors.red.withOpacity(0.25)
        ..strokeWidth = 1.5;
      final highY = toY(high!);
      canvas.drawLine(
        Offset(horizontalPadding, highY),
        Offset(size.width - horizontalPadding, highY),
        highPaint,
      );
    }

    final path = Path();
    final pointPaint = Paint()..color = color;
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (var index = 0; index < values.length; index++) {
      final dx = values.length == 1
          ? size.width / 2
          : horizontalPadding + (usableWidth * index / (values.length - 1));
      final dy = toY(values[index]);
      if (index == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
      canvas.drawCircle(Offset(dx, dy), 4, pointPaint);
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.low != low ||
        oldDelegate.high != high ||
        oldDelegate.color != color;
  }
}
