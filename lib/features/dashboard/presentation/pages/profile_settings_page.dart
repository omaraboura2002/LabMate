import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../shared/presentation/responsive/app_breakpoints.dart';
import '../../../shared/presentation/responsive/responsive_content_wrapper.dart';

class ProfileSettingsPage extends ConsumerStatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  ConsumerState<ProfileSettingsPage> createState() =>
      _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends ConsumerState<ProfileSettingsPage> {
  late final TextEditingController _ageController;
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late ProfileGender _gender;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user!;
    _ageController = TextEditingController(
      text: user.age == 0 ? '' : user.age.toString(),
    );
    _gender = user.gender;
  }

  @override
  void dispose() {
    _ageController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final l10n = context.l10n;
    final age = int.tryParse(_ageController.text.trim());
    if (age == null || age <= 0 || age > 120) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidAge)),
      );
      return;
    }

    final success = await ref.read(authControllerProvider.notifier).updateProfile(
          age: age,
          gender: _gender,
        );
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? l10n.profileUpdated : l10n.comingSoon)),
    );
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) {
      return;
    }
    context.go(AppRoute.welcome.path);
  }

  Future<void> _changePassword() async {
    final l10n = context.l10n;
    final user = ref.read(authControllerProvider).user;

    if (user == null) {
      return;
    }
    if (user.isGuest) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.guestCannotChangePassword)),
      );
      return;
    }

    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (currentPassword.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.currentPasswordRequired)),
      );
      return;
    }
    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.newPasswordRequired)),
      );
      return;
    }
    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.passwordsDoNotMatch)),
      );
      return;
    }

    final success = await ref.read(authControllerProvider.notifier).changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );

    if (!mounted) {
      return;
    }

    if (success) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? l10n.passwordUpdated
              : (ref.read(authControllerProvider).errorMessage ?? l10n.comingSoon),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return ResponsiveContentWrapper(
      padding: EdgeInsets.zero,
      child: ListView(
        padding: AppBreakpoints.pagePaddingFor(context),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user.displayName),
              subtitle: Text('${l10n.role}: ${l10n.roleLabel(user.role)}'),
              trailing: user.isGuest ? Chip(label: Text(l10n.guest)) : null,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.age,
                      hintText: l10n.ageHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ProfileGender>(
                    value: _gender,
                    items: ProfileGender.values
                        .map(
                          (gender) => DropdownMenuItem(
                            value: gender,
                            child: Text(l10n.genderLabel(gender)),
                          ),
                        )
                        .toList(),
                    onChanged: user.isGuest
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _gender = value);
                            }
                          },
                    decoration: InputDecoration(labelText: l10n.gender),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        user.isGuest || authState.isLoading ? null : _saveProfile,
                    child: Text(l10n.saveProfile),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.changePassword,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.changePasswordSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _currentPasswordController,
                    obscureText: true,
                    enabled: !user.isGuest,
                    decoration: InputDecoration(
                      labelText: l10n.currentPassword,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _newPasswordController,
                    obscureText: true,
                    enabled: !user.isGuest,
                    decoration: InputDecoration(
                      labelText: l10n.newPassword,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    enabled: !user.isGuest,
                    decoration: InputDecoration(
                      labelText: l10n.confirmPassword,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: user.isGuest || authState.isLoading
                        ? null
                        : _changePassword,
                    icon: const Icon(Icons.lock_reset),
                    label: Text(l10n.changePassword),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.disclaimerTitle),
              subtitle: Text(l10n.noDiagnosis),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: authState.isLoading ? null : _signOut,
            icon: const Icon(Icons.logout),
            label: Text(l10n.logout),
          ),
        ],
      ),
    );
  }
}
