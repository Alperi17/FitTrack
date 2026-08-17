import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmationController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final state = ref.watch(authControllerProvider);
    final authEvent = ref.watch(authEventProvider).value;
    final isRecovery = authEvent?.isPasswordRecovery ?? false;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.fitness_center,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isRecovery
                          ? localizations.newPasswordTitle
                          : localizations.appName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isRecovery
                          ? localizations.newPasswordDescription
                          : state.mode == AuthMode.forgotPassword
                          ? localizations.resetPasswordDescription
                          : localizations.authSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 32),
                    if (isRecovery)
                      _buildRecoveryForm(localizations, state)
                    else if (state.mode == AuthMode.forgotPassword)
                      _buildForgotPasswordForm(localizations, state)
                    else
                      _buildAuthenticationForm(localizations, state),
                    if (authEvent?.error != null) ...[
                      const SizedBox(height: 16),
                      _StatusMessage(
                        icon: Icons.link_off_outlined,
                        message: localizations.invalidAuthLink,
                        isError: true,
                      ),
                    ],
                    if (state.error != null) ...[
                      const SizedBox(height: 16),
                      _StatusMessage(
                        icon: Icons.error_outline,
                        message: localizations.authError,
                        isError: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticationForm(
    AppLocalizations localizations,
    AuthFormState state,
  ) {
    final isSignIn = state.mode == AuthMode.signIn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<AuthMode>(
          segments: [
            ButtonSegment(
              value: AuthMode.signIn,
              icon: const Icon(Icons.login),
              label: Text(localizations.signIn),
            ),
            ButtonSegment(
              value: AuthMode.signUp,
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(localizations.signUp),
            ),
          ],
          selected: {state.mode},
          onSelectionChanged: state.isLoading
              ? null
              : (selection) => _setMode(selection.first),
        ),
        const SizedBox(height: 24),
        _emailField(localizations, enabled: !state.isLoading),
        const SizedBox(height: 16),
        _passwordField(
          localizations,
          enabled: !state.isLoading,
          isSignIn: isSignIn,
          onSubmitted: (_) => _submit(),
        ),
        if (isSignIn)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: state.isLoading
                  ? null
                  : () => _setMode(AuthMode.forgotPassword),
              child: Text(localizations.forgotPassword),
            ),
          ),
        if (state.confirmationSent) ...[
          const SizedBox(height: 16),
          _ConfirmationPanel(
            state: state,
            localizations: localizations,
            onResend: () => ref
                .read(authControllerProvider.notifier)
                .resendVerification(email: _emailController.text.trim()),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: state.isLoading ? null : _submit,
          icon: _buttonIcon(
            state,
            isSignIn ? Icons.login : Icons.person_add_alt_1,
          ),
          label: Text(isSignIn ? localizations.signIn : localizations.signUp),
        ),
      ],
    );
  }

  Widget _buildForgotPasswordForm(
    AppLocalizations localizations,
    AuthFormState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          localizations.resetPasswordTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        _emailField(localizations, enabled: !state.isLoading),
        if (state.passwordResetSent) ...[
          const SizedBox(height: 16),
          _StatusMessage(
            icon: Icons.mark_email_read_outlined,
            message: localizations.resetEmailSent,
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: state.isLoading ? null : _requestPasswordReset,
          icon: _buttonIcon(state, Icons.outgoing_mail),
          label: Text(localizations.sendResetLink),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: state.isLoading ? null : () => _setMode(AuthMode.signIn),
          icon: const Icon(Icons.arrow_back),
          label: Text(localizations.backToSignIn),
        ),
      ],
    );
  }

  Widget _buildRecoveryForm(
    AppLocalizations localizations,
    AuthFormState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _passwordField(
          localizations,
          enabled: !state.isLoading,
          label: localizations.newPassword,
          onSubmitted: (_) {},
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('password-confirmation-field'),
          controller: _passwordConfirmationController,
          enabled: !state.isLoading,
          obscureText: _obscureConfirmation,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _updatePassword(),
          decoration: InputDecoration(
            labelText: localizations.confirmPassword,
            prefixIcon: const Icon(Icons.lock_reset_outlined),
            suffixIcon: IconButton(
              tooltip: _obscureConfirmation
                  ? localizations.showPassword
                  : localizations.hidePassword,
              onPressed: () =>
                  setState(() => _obscureConfirmation = !_obscureConfirmation),
              icon: Icon(
                _obscureConfirmation
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          validator: (value) => value != _passwordController.text
              ? localizations.passwordsDoNotMatch
              : null,
        ),
        if (state.passwordUpdated) ...[
          const SizedBox(height: 16),
          _StatusMessage(
            icon: Icons.check_circle_outline,
            message: localizations.passwordUpdated,
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: state.isLoading ? null : _updatePassword,
          icon: _buttonIcon(state, Icons.password_outlined),
          label: Text(localizations.updatePassword),
        ),
      ],
    );
  }

  Widget _emailField(AppLocalizations localizations, {required bool enabled}) {
    return TextFormField(
      key: const Key('auth-email-field'),
      controller: _emailController,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: localizations.email,
        prefixIcon: const Icon(Icons.mail_outline),
      ),
      validator: (value) {
        final email = value?.trim() ?? '';
        return !email.contains('@') || !email.contains('.')
            ? localizations.invalidEmail
            : null;
      },
    );
  }

  Widget _passwordField(
    AppLocalizations localizations, {
    required bool enabled,
    bool isSignIn = false,
    String? label,
    required ValueChanged<String> onSubmitted,
  }) {
    return TextFormField(
      key: const Key('auth-password-field'),
      controller: _passwordController,
      enabled: enabled,
      obscureText: _obscurePassword,
      autofillHints: isSignIn
          ? const [AutofillHints.password]
          : const [AutofillHints.newPassword],
      textInputAction: TextInputAction.done,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label ?? localizations.password,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _obscurePassword
              ? localizations.showPassword
              : localizations.hidePassword,
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (value) =>
          (value ?? '').length < 8 ? localizations.passwordTooShort : null,
    );
  }

  Widget _buttonIcon(AuthFormState state, IconData icon) {
    return state.isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon);
  }

  void _setMode(AuthMode mode) {
    _formKey.currentState?.reset();
    ref.read(authControllerProvider.notifier).setMode(mode);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref
        .read(authControllerProvider.notifier)
        .submit(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  void _requestPasswordReset() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email: _emailController.text.trim());
  }

  void _updatePassword() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref
        .read(authControllerProvider.notifier)
        .updatePassword(password: _passwordController.text);
  }
}

class _ConfirmationPanel extends StatelessWidget {
  const _ConfirmationPanel({
    required this.state,
    required this.localizations,
    required this.onResend,
  });

  final AuthFormState state;
  final AppLocalizations localizations;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final cooldown = state.resendCooldownSeconds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          localizations.checkEmailTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(localizations.checkEmailDescription),
        const SizedBox(height: 12),
        _StatusMessage(
          icon: Icons.mark_email_read_outlined,
          message: state.verificationResent
              ? localizations.verificationEmailResent
              : localizations.confirmationEmailSent,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: state.isLoading || cooldown > 0 ? null : onResend,
          icon: const Icon(Icons.refresh),
          label: Text(
            cooldown > 0
                ? localizations.resendCooldown(cooldown)
                : localizations.resendVerification,
          ),
        ),
      ],
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.message,
    this.isError = false,
  });

  final IconData icon;
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = isError ? colors.error : colors.primary;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}
