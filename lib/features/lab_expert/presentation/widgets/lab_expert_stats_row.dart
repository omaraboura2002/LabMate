import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';

class LabExpertStatsRow extends StatelessWidget {
  const LabExpertStatsRow({
    super.key,
    required this.total,
    required this.active,
    required this.inactive,
  });

  final int total;
  final int active;
  final int inactive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _SummaryChip(
          icon: Icons.list_alt_outlined,
          label: '${l10n.labExpertTotalTests}: $total',
        ),
        _SummaryChip(
          icon: Icons.check_circle_outline,
          label: '${l10n.labExpertActiveTests}: $active',
        ),
        _SummaryChip(
          icon: Icons.pause_circle_outline,
          label: '${l10n.labExpertInactiveTests}: $inactive',
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
