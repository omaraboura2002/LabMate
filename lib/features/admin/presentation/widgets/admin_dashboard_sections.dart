import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../shared/presentation/responsive/responsive_grid.dart';
import '../../../shared/presentation/widgets/status_badge.dart';
import '../../data/models/admin_app_settings.dart';
import '../../data/models/admin_dashboard_stats.dart';
import '../../data/models/admin_log_entry.dart';
import '../../data/models/admin_managed_user.dart';

class AdminStatsGrid extends StatelessWidget {
  const AdminStatsGrid({super.key, required this.stats});

  final AdminDashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = [
      _StatCard(
        title: l10n.adminTotalUsers,
        value: stats.totalUsers.toString(),
        icon: Icons.people_outline,
      ),
      _StatCard(
        title: l10n.adminTotalLabResults,
        value: stats.totalLabResults.toString(),
        icon: Icons.biotech_outlined,
      ),
      _StatCard(
        title: l10n.adminTotalMedicalTests,
        value: stats.totalMedicalTests.toString(),
        icon: Icons.science_outlined,
      ),
      _StatCard(
        title: l10n.adminCriticalResults,
        value: stats.criticalResultsCount.toString(),
        icon: Icons.warning_amber_outlined,
        highlight: true,
      ),
    ];

    return ResponsiveGrid(
      minItemWidth: 220,
      maxColumns: 4,
      spacing: 12,
      mainAxisExtent: 144,
      children: cards,
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
    );
  }
}

class AdminSettingsPanel extends StatelessWidget {
  const AdminSettingsPanel({
    super.key,
    required this.settings,
    required this.isSaving,
    required this.onGuestModeChanged,
    required this.onMaintenanceChanged,
  });

  final AdminAppSettings settings;
  final bool isSaving;
  final ValueChanged<bool> onGuestModeChanged;
  final ValueChanged<bool> onMaintenanceChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            value: settings.guestModeEnabled,
            onChanged: isSaving ? null : onGuestModeChanged,
            title: Text(l10n.adminGuestModeEnabled),
          ),
          const Divider(height: 1),
          SwitchListTile(
            value: settings.maintenanceMode,
            onChanged: isSaving ? null : onMaintenanceChanged,
            title: Text(l10n.adminMaintenanceMode),
          ),
          if (isSaving) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

class AdminUserManagementCard extends StatelessWidget {
  const AdminUserManagementCard({
    super.key,
    required this.user,
    required this.isBusy,
    required this.isCurrentAdmin,
    required this.onRoleChanged,
    required this.onEnabledChanged,
  });

  final AdminManagedUser user;
  final bool isBusy;
  final bool isCurrentAdmin;
  final ValueChanged<UserRole> onRoleChanged;
  final ValueChanged<bool> onEnabledChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canEdit = !isBusy && !isCurrentAdmin;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 440;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          child: Text(
                            user.displayName.isNotEmpty
                                ? user.displayName.substring(0, 1).toUpperCase()
                                : '?',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                user.identifier,
                                maxLines: compact ? 2 : 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StatusBadge(
                      label: user.isEnabled
                          ? l10n.adminAccountEnabled
                          : l10n.adminAccountDisabled,
                      color: user.isEnabled
                          ? Colors.green
                          : Theme.of(context).colorScheme.outline,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserRole>(
              value: user.role,
              decoration: InputDecoration(labelText: l10n.role),
              items: UserRole.values
                  .map(
                    (role) => DropdownMenuItem<UserRole>(
                      value: role,
                      child: Text(l10n.roleLabel(role)),
                    ),
                  )
                  .toList(),
              onChanged: canEdit
                  ? (value) {
                      if (value != null && value != user.role) {
                        onRoleChanged(value);
                      }
                    }
                  : null,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: user.isEnabled,
              onChanged: canEdit ? onEnabledChanged : null,
              title: Text(
                user.isEnabled
                    ? l10n.adminAccountEnabled
                    : l10n.adminAccountDisabled,
              ),
            ),
            if (isCurrentAdmin)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.adminCurrentAccountNotice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (isBusy) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}

class AdminLogCard extends StatelessWidget {
  const AdminLogCard({super.key, required this.entry});

  final AdminLogEntry entry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.receipt_long_outlined),
        title: Text(entry.action),
        subtitle: Text(
          '${entry.actorName}\n${entry.details}\n${_formatDate(entry.createdAt)}',
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Unknown time';
    }

    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }
}
