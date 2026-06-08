import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../medical_tests/domain/entities/medical_test_definition.dart';
import '../../../shared/presentation/widgets/status_badge.dart';

class LabExpertTestCard extends StatelessWidget {
  const LabExpertTestCard({
    super.key,
    required this.test,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final MedicalTestDefinition test;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inactiveColor = Theme.of(context).colorScheme.outline;
    final activeColor = Theme.of(context).colorScheme.primary;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: isBusy ? null : onEdit,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    child: Icon(Icons.science_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          test.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${test.shortName} • ${test.category} • ${test.sampleType}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.unit}: ${test.unit}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StatusBadge(
                label:
                    test.active
                        ? l10n.labExpertStatusActive
                        : l10n.labExpertStatusInactive,
                color: test.active ? activeColor : inactiveColor,
                icon: test.active
                    ? Icons.verified_outlined
                    : Icons.pause_circle_outline,
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.no_meals_outlined, size: 18),
                      label: Text(
                        test.fastingRequired
                            ? '${test.fastingDurationHours} ${l10n.hours}'
                            : l10n.notRequired,
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.category_outlined, size: 18),
                      label: Text(test.category),
                    ),
                    Chip(
                      avatar: const Icon(Icons.science_outlined, size: 18),
                      label: Text(test.sampleType),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: isBusy ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l10n.labExpertEditTest),
                  ),
                  OutlinedButton.icon(
                    onPressed: isBusy ? null : onToggleActive,
                    icon: Icon(
                      test.active
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                    ),
                    label: Text(
                      test.active
                          ? l10n.labExpertDeactivate
                          : l10n.labExpertActivate,
                    ),
                  ),
                ],
              ),
              if (isBusy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
