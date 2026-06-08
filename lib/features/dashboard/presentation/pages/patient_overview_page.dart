import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../medical_tests/application/lab_result_interpreter.dart';
import '../../../medical_tests/application/medical_reference_providers.dart';
import '../../../medical_tests/data/repositories/patient_lab_results_repository.dart';
import '../../../medical_tests/domain/entities/interpreted_test_result.dart';
import '../../../medical_tests/domain/entities/medical_test_definition.dart';
import '../../../medical_tests/domain/entities/medical_test_reference.dart';
import '../../../shared/presentation/responsive/app_breakpoints.dart';
import '../../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../../shared/presentation/responsive/responsive_grid.dart';
import '../../../shared/presentation/widgets/status_badge.dart';
import '../../application/patient_insights_service.dart';
import '../../models/health_metric.dart';
import '../../models/lab_test.dart';

class PatientOverviewPage extends ConsumerStatefulWidget {
  const PatientOverviewPage({
    super.key,
    required this.isGuest,
    required this.onNavigateToTab,
  });

  final bool isGuest;
  final ValueChanged<int> onNavigateToTab;

  @override
  ConsumerState<PatientOverviewPage> createState() =>
      _PatientOverviewPageState();
}

class _PatientOverviewPageState extends ConsumerState<PatientOverviewPage> {
  final _valueController = TextEditingController();
  String? _selectedTestId;
  InterpretedTestResult? _interpretedResult;
  bool _isSaving = false;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _interpret(MedicalTestReference reference) async {
    final l10n = context.l10n;
    final value = double.tryParse(_valueController.text.trim());
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.enterNumericValue)),
      );
      return;
    }

    final result = ref.read(labResultInterpreterProvider).interpret(
          reference: reference,
          enteredValue: value,
        );

    setState(() {
      _interpretedResult = result;
    });
  }

  Future<void> _saveResult(MedicalTestReference reference) async {
    final l10n = context.l10n;
    final user = ref.read(authControllerProvider).user;
    final result = _interpretedResult;

    if (result == null || user == null || !_canSaveForUser(user)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.signInToSaveResults)),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(patientLabResultsRepositoryProvider).saveResult(
            user: user,
            reference: reference,
            interpretedResult: result,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.resultSavedSuccessfully)),
      );
    } on PatientLabResultSaveException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().isEmpty
                ? l10n.couldNotSaveResult
                : error.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  bool _canSaveForUser(AppUser user) {
    return !user.isGuest && user.role == UserRole.patient;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUser = ref.watch(authControllerProvider).user;
    final testsAsync = ref.watch(medicalTestsProvider);
    final selectedReferenceAsync = _selectedTestId == null
        ? null
        : ref.watch(medicalTestReferenceProvider(_selectedTestId!));
    final historyAsync = ref.watch(patientLabResultsProvider);
    final insightsService = ref.watch(patientInsightsServiceProvider);

    return ResponsiveContentWrapper(
      padding: EdgeInsets.zero,
      child: ListView(
        padding: AppBreakpoints.pagePaddingFor(context, top: 16, bottom: 28),
        children: [
          _WelcomeHeroCard(user: currentUser),
          const SizedBox(height: 12),
          if (widget.isGuest) ...[
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(l10n.limitedAccess),
                subtitle: Text(l10n.guestDisclaimer),
              ),
            ),
            const SizedBox(height: 12),
          ],
          historyAsync.when(
            data: (results) {
              final statusInsight = insightsService.buildStatus(results);
              final latestInsight = insightsService.latestResultInsight(results);
              final metrics = insightsService.buildMetrics(results);
              final trendSeries = insightsService.buildTrendSeries(results);

              return Column(
                children: [
                  _StatusHeroCard(
                    insight: statusInsight,
                    latestResult: latestInsight?.latestResult,
                  ),
                  const SizedBox(height: 12),
                  _QuickActionsCard(
                    onOpenTests: () => widget.onNavigateToTab(1),
                    onOpenHistory: () => widget.onNavigateToTab(2),
                    onOpenCoach: () => widget.onNavigateToTab(3),
                  ),
                  const SizedBox(height: 12),
                  _LatestResultCard(
                    latestResult: latestInsight?.latestResult,
                  ),
                  const SizedBox(height: 12),
                  _OverviewTrendCard(trendSeries: trendSeries),
                  const SizedBox(height: 12),
                  _RecommendationsCard(
                    recommendations: latestInsight?.recommendations ?? const [],
                  ),
                  const SizedBox(height: 12),
                  _LatestReadingsCard(metrics: metrics),
                  const SizedBox(height: 12),
                  _RecentResultsCard(
                    results: insightsService.sortedByNewest(results),
                  ),
                ],
              );
            },
            loading: () => const _LoadingOverviewState(),
            error: (error, _) => _ErrorOverviewState(message: error.toString()),
          ),
          const SizedBox(height: 12),
          _QuickResultEntryCard(
            testsAsync: testsAsync,
            selectedReferenceAsync: selectedReferenceAsync,
            selectedTestId: _selectedTestId,
            valueController: _valueController,
            interpretedResult: _interpretedResult,
            isSaving: _isSaving,
            canSave: currentUser != null && _canSaveForUser(currentUser),
            onSelectTest: (value) {
              setState(() {
                _selectedTestId = value;
                _interpretedResult = null;
              });
            },
            onInterpret: _interpret,
            onSave: _saveResult,
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.disclaimerTitle),
              subtitle: Text(l10n.disclaimerBody),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard({required this.user});

  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final greetingName = _preferredName(user?.displayName);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.16),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.16),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.waving_hand_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greetingName == null
                        ? l10n.patientGreetingGuestTitle
                        : l10n.patientGreetingTitle(greetingName),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.patientGreetingSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.92),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _preferredName(String? displayName) {
    final trimmed = displayName?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.isEmpty ? trimmed : parts.first;
  }
}

class _StatusHeroCard extends StatelessWidget {
  const _StatusHeroCard({
    required this.insight,
    required this.latestResult,
  });

  final PatientStatusInsight insight;
  final LabTest? latestResult;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (insight.level) {
      PatientStatusLevel.noData => l10n.patientStatusNoData,
      PatientStatusLevel.good => l10n.patientStatusGood,
      PatientStatusLevel.moderate => l10n.patientStatusModerate,
      PatientStatusLevel.critical => l10n.patientStatusCritical,
    };
    final subtitle = switch (insight.level) {
      PatientStatusLevel.noData => l10n.patientStatusNoDataSubtitle,
      PatientStatusLevel.good => l10n.patientStatusGoodSubtitle,
      PatientStatusLevel.moderate => l10n.patientStatusModerateSubtitle,
      PatientStatusLevel.critical => l10n.patientStatusCriticalSubtitle,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: insight.color.withOpacity(0.14),
                  child: Icon(insight.icon, color: insight.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.patientStatusTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: insight.color,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (latestResult != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${l10n.latestResult}: ${latestResult!.name} • ${latestResult!.status} • ${latestResult!.date}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard({
    required this.onOpenTests,
    required this.onOpenHistory,
    required this.onOpenCoach,
  });

  final VoidCallback onOpenTests;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenCoach;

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
              l10n.quickActionsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onOpenTests,
                  icon: const Icon(Icons.biotech_outlined),
                  label: Text(l10n.tests),
                ),
                FilledButton.tonalIcon(
                  onPressed: onOpenHistory,
                  icon: const Icon(Icons.timeline_outlined),
                  label: Text(l10n.history),
                ),
                FilledButton.tonalIcon(
                  onPressed: onOpenCoach,
                  icon: const Icon(Icons.smart_toy_outlined),
                  label: Text(l10n.coach),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestResultCard extends StatelessWidget {
  const _LatestResultCard({
    required this.latestResult,
  });

  final LabTest? latestResult;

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
              l10n.latestResultSummaryTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (latestResult == null)
              _SectionEmptyState(
                icon: Icons.inbox_outlined,
                message: l10n.noLabResultsYet,
              )
            else
              _RecentResultTile(
                result: latestResult!,
                showExplanation: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTrendCard extends StatelessWidget {
  const _OverviewTrendCard({
    required this.trendSeries,
  });

  final TrendSeries? trendSeries;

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
              l10n.trendChart,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (trendSeries == null)
              _SectionEmptyState(
                icon: Icons.show_chart,
                message: l10n.noChartDataYet,
              )
            else ...[
              Text(
                trendSeries!.testName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 180,
                child: CustomPaint(
                  painter: _TrendLinePainter(
                    values: trendSeries!.results
                        .map((item) => item.value ?? 0)
                        .toList(growable: false),
                    low: trendSeries!.results.last.referenceLow,
                    high: trendSeries!.results.last.referenceHigh,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  child: Container(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: trendSeries!.results
                    .map(
                      (item) => Text(
                        '${item.date}: ${item.value} ${item.unit}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecommendationsCard extends StatelessWidget {
  const _RecommendationsCard({
    required this.recommendations,
  });

  final List<String> recommendations;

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
              l10n.recommendationsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (recommendations.isEmpty)
              _SectionEmptyState(
                icon: Icons.lightbulb_outline,
                message: l10n.noRecommendationsYet,
              )
            else
              ...recommendations
                  .take(4)
                  .map((item) => _BulletText(text: item)),
          ],
        ),
      ),
    );
  }
}

class _LatestReadingsCard extends StatelessWidget {
  const _LatestReadingsCard({
    required this.metrics,
  });

  final List<HealthMetric> metrics;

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
              l10n.latestReadingsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (metrics.isEmpty)
              _SectionEmptyState(
                icon: Icons.monitor_heart_outlined,
                message: l10n.noLabResultsYet,
              )
            else
              ResponsiveGrid(
                minItemWidth: 210,
                maxColumns: 3,
                spacing: 10,
                mainAxisExtent: 104,
                children: metrics.map((metric) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          metric.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            metric.value,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickResultEntryCard extends StatelessWidget {
  const _QuickResultEntryCard({
    required this.testsAsync,
    required this.selectedReferenceAsync,
    required this.selectedTestId,
    required this.valueController,
    required this.interpretedResult,
    required this.isSaving,
    required this.canSave,
    required this.onSelectTest,
    required this.onInterpret,
    required this.onSave,
  });

  final AsyncValue<List<MedicalTestDefinition>> testsAsync;
  final AsyncValue<MedicalTestReference?>? selectedReferenceAsync;
  final String? selectedTestId;
  final TextEditingController valueController;
  final InterpretedTestResult? interpretedResult;
  final bool isSaving;
  final bool canSave;
  final ValueChanged<String?> onSelectTest;
  final ValueChanged<MedicalTestReference> onInterpret;
  final ValueChanged<MedicalTestReference> onSave;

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
              l10n.quickResultEntry,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(l10n.quickResultEntrySubtitle),
            const SizedBox(height: 12),
            testsAsync.when(
              data: (tests) {
                return DropdownButtonFormField<String>(
                  value: selectedTestId,
                  decoration: InputDecoration(
                    labelText: l10n.selectMedicalTest,
                  ),
                  items: tests
                      .map(
                        (test) => DropdownMenuItem<String>(
                          value: test.id,
                          child: Text(
                            '${test.name} (${test.shortName})',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onSelectTest,
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
              error: (error, _) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.error_outline),
                title: Text(l10n.referenceDataUnavailable),
                subtitle: Text(error.toString()),
              ),
            ),
            if (selectedReferenceAsync != null) ...[
              const SizedBox(height: 12),
              selectedReferenceAsync!.when(
                data: (reference) {
                  if (reference == null) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.warning_amber_outlined),
                      title: Text(l10n.referenceDataUnavailable),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.normalRange}: ${reference.referenceRange.normalText} ${reference.referenceRange.unit}',
                      ),
                      Text(
                        '${l10n.sampleType}: ${reference.test.sampleType}',
                      ),
                      const SizedBox(height: 12),
                      if (_supportsSingleNumericValue(reference)) ...[
                        TextField(
                          controller: valueController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                '${l10n.enterResultValue} (${reference.test.unit})',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton.icon(
                              onPressed: () => onInterpret(reference),
                              icon: const Icon(Icons.analytics_outlined),
                              label: Text(l10n.interpretResult),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: canSave &&
                                      !isSaving &&
                                      interpretedResult != null
                                  ? () => onSave(reference)
                                  : null,
                              icon: isSaving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                isSaving
                                    ? l10n.savingResult
                                    : l10n.saveInterpretedResult,
                              ),
                            ),
                          ],
                        ),
                      ] else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(l10n.panelTestNotice),
                        ),
                      if (interpretedResult != null) ...[
                        const SizedBox(height: 16),
                        _OverviewResultSummary(result: interpretedResult!),
                      ],
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(),
                ),
                error: (error, _) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.error_outline),
                  title: Text(l10n.referenceDataUnavailable),
                  subtitle: Text(error.toString()),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

bool _supportsSingleNumericValue(MedicalTestReference reference) {
  return reference.referenceRange.low != null ||
      reference.referenceRange.high != null;
}

class _OverviewResultSummary extends StatelessWidget {
  const _OverviewResultSummary({required this.result});

  final InterpretedTestResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (result.classification) {
      TestResultClassification.low => (l10n.lowResult, Colors.orange),
      TestResultClassification.normal => (l10n.normalResult, Colors.green),
      TestResultClassification.high => (l10n.highResult, Colors.redAccent),
      TestResultClassification.unavailable => (
          l10n.unavailableResult,
          Colors.blueGrey,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(label),
                backgroundColor: color.withOpacity(0.15),
                side: BorderSide(color: color.withOpacity(0.2)),
                labelStyle: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (result.isCritical)
                Chip(
                  label: Text(l10n.criticalAlert),
                  backgroundColor: Colors.red.withOpacity(0.12),
                  side: BorderSide(color: Colors.red.withOpacity(0.2)),
                  labelStyle: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          if (result.alertMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              result.alertMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(result.explanation),
          const SizedBox(height: 8),
          Text(
            result.disclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RecentResultsCard extends StatelessWidget {
  const _RecentResultsCard({
    required this.results,
  });

  final List<LabTest> results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recent = results.take(3).toList(growable: false);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.recentResults,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (recent.isEmpty)
              _SectionEmptyState(
                icon: Icons.history,
                message: l10n.noRecentResults,
              )
            else
              ...recent.map(
                (result) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RecentResultTile(result: result),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecentResultTile extends StatelessWidget {
  const _RecentResultTile({
    required this.result,
    this.showExplanation = false,
  });

  final LabTest result;
  final bool showExplanation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = switch (result.status.toLowerCase()) {
      'low' => Colors.orange,
      'high' => Colors.redAccent,
      'normal' => Colors.green,
      _ => Colors.blueGrey,
    };

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.15),
        child: Icon(Icons.biotech, color: color),
      ),
      title: Text(result.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.date,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text('${l10n.resultValue}: ${result.value ?? '-'} ${result.unit}'),
          if (showExplanation && result.explanation.isNotEmpty)
            Text(
              result.explanation,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      trailing: StatusBadge(
        label: result.status,
        color: color,
      ),
    );
  }
}

class _LoadingOverviewState extends StatelessWidget {
  const _LoadingOverviewState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ],
    );
  }
}

class _ErrorOverviewState extends StatelessWidget {
  const _ErrorOverviewState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(context.l10n.historyLoadError),
        subtitle: Text(message),
      ),
    );
  }
}

class _SectionEmptyState extends StatelessWidget {
  const _SectionEmptyState({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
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

    final minReference = [if (low != null) low!, ...values].reduce(
      (left, right) => left < right ? left : right,
    );
    final maxReference = [if (high != null) high!, ...values].reduce(
      (left, right) => left > right ? left : right,
    );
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
