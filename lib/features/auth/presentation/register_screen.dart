import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../application/auth_controller.dart';
import '../domain/entities/app_user.dart';
import 'widgets/auth_scaffold.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _ageController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  AuthMethod _authMethod = AuthMethod.email;
  ProfileGender _gender = ProfileGender.preferNotToSay;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _ageController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final success = await ref.read(authControllerProvider.notifier).register(
          fullName: _nameController.text.trim(),
          identifier: _identifierController.text.trim(),
          password: _passwordController.text,
          age: int.parse(_ageController.text.trim()),
          gender: _gender,
          authMethod: _authMethod,
        );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.accountCreated)),
      );
    } else {
      final message =
          ref.read(authControllerProvider).errorMessage ?? l10n.incorrectCredentials;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);

    return AuthScaffold(
      title: l10n.registerTitle,
      subtitle: l10n.registerSubtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authState.isLoading) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 16),
            ],
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 360;
                if (compact) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.email),
                        selected: _authMethod == AuthMethod.email,
                        onSelected: (_) {
                          setState(() => _authMethod = AuthMethod.email);
                        },
                      ),
                      ChoiceChip(
                        label: Text(l10n.phone),
                        selected: _authMethod == AuthMethod.phone,
                        onSelected: (_) {
                          setState(() => _authMethod = AuthMethod.phone);
                        },
                      ),
                    ],
                  );
                }

                return SegmentedButton<AuthMethod>(
                  segments: [
                    ButtonSegment<AuthMethod>(
                      value: AuthMethod.email,
                      label: Text(l10n.email),
                    ),
                    ButtonSegment<AuthMethod>(
                      value: AuthMethod.phone,
                      label: Text(l10n.phone),
                    ),
                  ],
                  selected: {_authMethod},
                  onSelectionChanged: (selection) {
                    setState(() => _authMethod = selection.first);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.fullName),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? l10n.fullNameRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _identifierController,
              keyboardType: _authMethod == AuthMethod.email
                  ? TextInputType.emailAddress
                  : TextInputType.phone,
              decoration: InputDecoration(
                labelText: _authMethod == AuthMethod.email ? l10n.email : l10n.phone,
              ),
              validator: (value) {
                final normalizedValue = value?.trim() ?? '';
                if (normalizedValue.isEmpty) {
                  return l10n.identifierRequired;
                }
                if (_authMethod == AuthMethod.email &&
                    (!normalizedValue.contains('@') || !normalizedValue.contains('.'))) {
                  return l10n.invalidEmail;
                }
                if (_authMethod == AuthMethod.phone && normalizedValue.length < 8) {
                  return l10n.invalidPhone;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.age),
              validator: (value) {
                final parsed = int.tryParse(value ?? '');
                if ((value ?? '').trim().isEmpty) {
                  return l10n.ageRequired;
                }
                if (parsed == null || parsed <= 0 || parsed > 120) {
                  return l10n.invalidAge;
                }
                return null;
              },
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
              onChanged: (value) {
                if (value != null) {
                  setState(() => _gender = value);
                }
              },
              decoration: InputDecoration(labelText: l10n.gender),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.password),
              validator: (value) =>
                  value == null || value.length < 6 ? l10n.passwordRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.confirmPassword),
              validator: (value) =>
                  value != _passwordController.text ? l10n.passwordsDoNotMatch : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: authState.isLoading ? null : _submit,
              child: Text(l10n.createAccount),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => context.go(AppRoute.login.path),
              child: Text(l10n.login),
            ),
          ],
        ),
      ),
    );
  }
}
