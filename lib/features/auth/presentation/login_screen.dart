import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../data/repositories/mock_auth_repository.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _resetEmailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _showResetPassword = false;
  bool _isSendingReset = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _resetEmailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final success = await ref.read(authControllerProvider.notifier).signIn(
          identifier: _identifierController.text.trim(),
          password: _passwordController.text,
        );
    if (!success && mounted) {
      final errorMessage = ref.read(authControllerProvider).errorMessage;
      final message = errorMessage == MockAuthRepository.accountDisabledErrorCode
          ? l10n.accountBannedMessage
          : errorMessage ?? l10n.incorrectCredentials;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _toggleResetPassword() {
    setState(() {
      _showResetPassword = !_showResetPassword;
      if (_showResetPassword &&
          _identifierController.text.contains('@') &&
          _resetEmailController.text.trim().isEmpty) {
        _resetEmailController.text = _identifierController.text.trim();
      }
    });
  }

  Future<void> _sendResetPasswordEmail() async {
    final l10n = context.l10n;
    final email = _resetEmailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.emailRequired)),
      );
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidEmail)),
      );
      return;
    }

    setState(() {
      _isSendingReset = true;
    });

    final success = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(email: email);

    if (!mounted) {
      return;
    }

    setState(() {
      _isSendingReset = false;
      if (success) {
        _showResetPassword = false;
      }
    });

    if (success) {
      _resetEmailController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.resetPasswordEmailSent)),
      );
      return;
    }

    final message =
        ref.read(authControllerProvider).errorMessage == MockAuthRepository.accountDisabledErrorCode
            ? l10n.accountBannedMessage
            : ref.read(authControllerProvider).errorMessage ??
                l10n.incorrectCredentials;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);

    return AuthScaffold(
      title: l10n.signInTitle,
      subtitle: l10n.signInSubtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authState.isLoading) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _identifierController,
              decoration: InputDecoration(labelText: l10n.loginIdentifier),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? l10n.identifierRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.password),
              validator: (value) =>
                  value == null || value.length < 6 ? l10n.passwordRequired : null,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: authState.isLoading ? null : _toggleResetPassword,
                child: Text(
                  _showResetPassword ? l10n.cancel : l10n.forgotPassword,
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 180),
              crossFadeState: _showResetPassword
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.resetPasswordTitle,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.resetPasswordSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _resetEmailController,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          enabled: !_isSendingReset,
                          decoration: InputDecoration(
                            labelText: l10n.email,
                            hintText: 'name@example.com',
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: _isSendingReset ? null : _sendResetPasswordEmail,
                          child: _isSendingReset
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(l10n.sendResetLink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              secondChild: const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: authState.isLoading ? null : _submit,
              child: Text(l10n.signIn),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => context.go(AppRoute.register.path),
              child: Text(l10n.createAccount),
            ),
          ],
        ),
      ),
    );
  }
}
