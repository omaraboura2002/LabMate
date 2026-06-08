import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import 'responsive/responsive_content_wrapper.dart';
import 'responsive/responsive_scaffold.dart';

class RoleDashboardScaffold extends ConsumerWidget {
  const RoleDashboardScaffold({
    super.key,
    required this.title,
    required this.userName,
    required this.roleLabel,
    required this.summary,
    required this.capabilities,
  });

  final String title;
  final String userName;
  final String roleLabel;
  final String summary;
  final List<String> capabilities;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Directionality(
      textDirection: l10n.textDirection,
      child: ResponsiveScaffold(
        wrapBody: false,
        appBar: AppBar(
          title: Text(title),
          actions: [
            IconButton(
              onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout),
              tooltip: l10n.logout,
            ),
          ],
        ),
        body: ResponsiveContentWrapper(
          padding: EdgeInsets.zero,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.badge_outlined)),
                  title: Text(userName),
                  subtitle: Text(roleLabel),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(summary),
                ),
              ),
              const SizedBox(height: 12),
              ...capabilities.map(
                (capability) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(capability),
                  ),
                ),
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
        ),
      ),
    );
  }
}
