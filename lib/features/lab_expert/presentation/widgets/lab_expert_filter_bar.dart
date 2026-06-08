import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';

enum LabExpertFilter { all, active, inactive }

class LabExpertFilterBar extends StatelessWidget {
  const LabExpertFilterBar({
    super.key,
    required this.query,
    required this.onQueryChanged,
    required this.filter,
    required this.onFilterChanged,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final LabExpertFilter filter;
  final ValueChanged<LabExpertFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              initialValue: query.isEmpty ? null : query,
              onChanged: onQueryChanged,
              decoration: InputDecoration(
                hintText: l10n.labExpertSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.all),
                  selected: filter == LabExpertFilter.all,
                  onSelected: (_) => onFilterChanged(LabExpertFilter.all),
                ),
                ChoiceChip(
                  label: Text(l10n.labExpertActiveTests),
                  selected: filter == LabExpertFilter.active,
                  onSelected: (_) => onFilterChanged(LabExpertFilter.active),
                ),
                ChoiceChip(
                  label: Text(l10n.labExpertInactiveTests),
                  selected: filter == LabExpertFilter.inactive,
                  onSelected: (_) => onFilterChanged(LabExpertFilter.inactive),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
