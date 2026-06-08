import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../shared/presentation/responsive/app_breakpoints.dart';
import '../../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../../../shared/presentation/widgets/status_badge.dart';
import '../../data/lab_history_repository.dart';
import '../../models/lab_test.dart';

class LabHistoryPage extends ConsumerStatefulWidget {
  const LabHistoryPage({super.key});

  @override
  ConsumerState<LabHistoryPage> createState() => _LabHistoryPageState();
}

class _LabHistoryPageState extends ConsumerState<LabHistoryPage> {
  String? _selectedComparisonTestId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(labHistoryProvider);
    final currentUser = ref.watch(authControllerProvider).user;

    return historyAsync.when(
      data: (tests) {
        final comparisonGroups = _groupComparableResults(tests);
        final effectiveSelectedTestId =
            comparisonGroups.containsKey(_selectedComparisonTestId)
                ? _selectedComparisonTestId
                : comparisonGroups.keys.isNotEmpty
                    ? comparisonGroups.keys.first
                    : null;
        final selectedGroup = effectiveSelectedTestId == null
            ? null
            : comparisonGroups[effectiveSelectedTestId];

        return ResponsiveContentWrapper(
          padding: EdgeInsets.zero,
          child: ListView(
            padding: AppBreakpoints.pagePaddingFor(context),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.timeline),
                  title: Text(l10n.history),
                  subtitle: Text(
                    tests.isEmpty ? l10n.noHistoryYet : l10n.historyFlowReady,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: ListTile(
                  leading: Icon(
                    currentUser?.isGuest == true
                        ? Icons.info_outline
                        : Icons.cloud_done_outlined,
                  ),
                  title: Text(
                    currentUser?.isGuest == true
                        ? l10n.guestHistoryNote
                        : l10n.historyBackedByFirestore,
                  ),
                  subtitle: Text(l10n.numericTrendInfo),
                ),
              ),
              const SizedBox(height: 12),
              if (comparisonGroups.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.compareResults,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 12),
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
                          onChanged: (value) {
                            setState(() {
                              _selectedComparisonTestId = value;
                            });
                          },
                        ),
                        if (selectedGroup != null) ...[
                          const SizedBox(height: 16),
                          _ComparisonSummary(results: selectedGroup),
                          const SizedBox(height: 16),
                          _TrendChartCard(results: selectedGroup),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ...tests.map((test) => _HistoryTile(test: test)),
              if (tests.isEmpty)
                DashboardEmptyCard(
                  message: l10n.noHistoryYet,
                  icon: Icons.inbox_outlined,
                ),
            ],
          ),
        );
      },
      loading: () => Center(
        child: DashboardLoadingCard(message: l10n.loadingHistory),
      ),
      error: (error, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DashboardErrorCard(
            title: l10n.historyLoadError,
            message: error.toString(),
          ),
        ],
      ),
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
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.test});

  final LabTest test;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = switch (test.status.toLowerCase()) {
      'low' => Colors.orange,
      'high' => Colors.redAccent,
      'normal' => Colors.green,
      _ => Colors.blueGrey,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.biotech),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          test.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text('${l10n.collectedOn}: ${test.date}'),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: test.status,
                    color: color,
                  ),
                ],
              ),
              if (test.value != null) ...[
                const SizedBox(height: 12),
                Text(
                  '${l10n.resultValue}: ${test.value} ${test.unit}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
              if (test.isCritical) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.criticalAlert,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              if (test.explanation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(test.explanation),
              ],
            ],
          ),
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

    for (var i = 0; i < values.length; i++) {
      final dx = values.length == 1
          ? size.width / 2
          : horizontalPadding + (usableWidth * i / (values.length - 1));
      final dy = toY(values[i]);
      if (i == 0) {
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
