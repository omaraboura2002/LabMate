import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/router/app_router.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_scaffold.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);

    return AuthScaffold(
      title: l10n.welcomeTitle,
      subtitle: l10n.welcomeSubtitle,
      trailing: LanguageToggleButton(
        onToggle: () => ref.read(localeControllerProvider.notifier).toggle(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: authState.isLoading
                ? null
                : () async {
                    await ref
                        .read(authControllerProvider.notifier)
                        .continueAsGuest();
                  },
            icon: const Icon(Icons.person_outline),
            label: Text(l10n.guestMode),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => context.go(AppRoute.login.path),
            child: Text(l10n.login),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => context.go(AppRoute.register.path),
            child: Text(l10n.register),
          ),
          const SizedBox(height: 20),
          _NoticeCard(
            title: l10n.disclaimerTitle,
            body: l10n.disclaimerBody,
            icon: Icons.verified_user_outlined,
          ),
          const SizedBox(height: 12),
          _NoticeCard(
            title: l10n.guestMode,
            body: l10n.guestDisclaimer,
            icon: Icons.info_outline,
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
