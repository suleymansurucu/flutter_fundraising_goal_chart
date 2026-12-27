import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/platform/platform.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

const minPasswordLength = 8;

String? validateEmail(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((value ?? '').trim())
    ? null
    : 'Enter a valid email address';

String? validateNewPassword(String? value) =>
    (value ?? '').length < minPasswordLength
    ? 'Use at least $minPasswordLength characters'
    : null;

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.isNew = false,
    this.onSubmitted,
  });
  final TextEditingController controller;
  final String label;
  final bool isNew;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    onFieldSubmitted: (_) => widget.onSubmitted?.call(),
    validator: widget.isNew
        ? validateNewPassword
        : (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.isNew
          ? 'At least $minPasswordLength characters'
          : null,
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
  );
}

class _EmailField extends StatelessWidget {
  const _EmailField(this.controller);
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.emailAddress,
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.email],
    decoration: const InputDecoration(labelText: 'Email'),
    validator: validateEmail,
  );
}

/// Card with a form, one main button, an inline error and links underneath.
class _AuthCard extends StatefulWidget {
  const _AuthCard({
    required this.title,
    required this.button,
    required this.fields,
    required this.onSubmit,
    this.footer = const [],
  });

  final String title;
  final String button;
  final List<Widget> Function(VoidCallback submit) fields;
  final Future<void> Function() onSubmit;
  final List<Widget> footer;

  @override
  State<_AuthCard> createState() => _AuthCardState();
}

class _AuthCardState extends State<_AuthCard> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
    } catch (e) {
      debugPrint('$e');
      _error = e is UserFacingException
          ? e.message
          : 'Something went wrong. Please try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Title(
    title: '${widget.title} · Charity Progress',
    color: AppColors.primary,
    child: Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: TextButton(
                    onPressed: () => openMarketingSite('/'),
                    child: const Brand(),
                  ),
                ),
                const SizedBox(height: 16),
                Panel(
                  child: AutofillGroup(
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              widget.title,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 20),
                          for (final field in widget.fields(_submit)) ...[
                            field,
                            const SizedBox(height: 16),
                          ],
                          if (_error != null) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _error!,
                                style: const TextStyle(color: AppColors.danger),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: Text(_busy ? 'Please wait…' : widget.button),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...widget.footer,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, this.from});
  final String? from;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // After a successful sign-in the router leaves this page by itself.
  @override
  Widget build(BuildContext context) => _AuthCard(
    title: 'Sign in',
    button: 'Sign in',
    onSubmit: () => context.read<AuthController>().signIn(
      _email.text.trim(),
      _password.text,
    ),
    fields: (submit) => [
      _EmailField(_email),
      PasswordField(controller: _password, onSubmitted: submit),
    ],
    footer: [
      TextButton(
        onPressed: () => context.go(Routes.forgotPassword),
        child: const Text('Forgot your password?'),
      ),
      TextButton(
        onPressed: () =>
            context.go(Routes.withFrom(Routes.signUp, widget.from)),
        child: const Text('New here? Create a free account'),
      ),
    ],
  );
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key, this.from});
  final String? from;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _terms = TapGestureRecognizer()
    ..onTap = () => openMarketingSite('/terms');
  final _privacy = TapGestureRecognizer()
    ..onTap = () => openMarketingSite('/privacy');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(
      color: AppColors.primary,
      decoration: TextDecoration.underline,
    );
    return _AuthCard(
      title: 'Create your free account',
      button: 'Create account',
      onSubmit: () => context.read<AuthController>().signUp(
        _name.text.trim(),
        _email.text.trim(),
        _password.text,
      ),
      fields: (submit) => [
        TextFormField(
          controller: _name,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          decoration: const InputDecoration(
            labelText: 'Full name',
            counterText: '',
          ),
          validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null,
        ),
        _EmailField(_email),
        PasswordField(controller: _password, isNew: true, onSubmitted: submit),
        Text.rich(
          TextSpan(
            text: 'By creating an account you agree to the ',
            children: [
              TextSpan(text: 'Terms', style: link, recognizer: _terms),
              const TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: link,
                recognizer: _privacy,
              ),
              const TextSpan(text: '.'),
            ],
          ),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
      footer: [
        TextButton(
          onPressed: () =>
              context.go(Routes.withFrom(Routes.signIn, widget.from)),
          child: const Text('Already have an account? Sign in'),
        ),
      ],
    );
  }
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthCard(
    title: 'Reset your password',
    button: _sent ? 'Send again' : 'Send reset link',
    onSubmit: () async {
      await context.read<AuthController>().sendPasswordReset(
        _email.text.trim(),
      );
      _sent = true;
    },
    fields: (submit) => [
      _EmailField(_email),
      if (_sent)
        const Text(
          'If an account exists for this address, a reset link is on '
          'its way. Check your spam folder too.',
        ),
    ],
    footer: [
      TextButton(
        onPressed: () => context.go(Routes.signIn),
        child: const Text('Back to sign in'),
      ),
    ],
  );
}
