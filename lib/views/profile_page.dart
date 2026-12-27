import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/views/auth_pages.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    const gap = SizedBox(height: 16);
    return AppShell(
      title: 'Profile & security',
      backTo: Routes.dashboard,
      maxWidth: 640,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Panel(
            title: 'Your details',
            // Rebuilt once the saved profile arrives.
            child: _DetailsForm(
              key: ValueKey(auth.profile.isEmpty),
              profile: auth.profile,
            ),
          ),
          gap,
          const Panel(title: 'Change password', child: _PasswordForm()),
          gap,
          const Panel(title: 'Delete account', child: _DeleteAccount()),
        ],
      ),
    );
  }
}

class _DetailsForm extends StatefulWidget {
  const _DetailsForm({super.key, required this.profile});
  final Map<String, dynamic> profile;

  @override
  State<_DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends State<_DetailsForm> {
  static const _labels = {
    'fullName': 'Full name',
    'communityName': 'Organization (optional)',
    'addressLine1': 'Address (optional)',
    'city': 'City (optional)',
    'state': 'State or region (optional)',
    'zipCode': 'Postal code (optional)',
  };
  late final _fields = {
    for (final key in _labels.keys)
      key: TextEditingController(text: widget.profile[key] as String? ?? ''),
  };
  bool _saving = false;

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await attempt(
      context,
      () => context.read<AuthController>().updateProfile({
        for (final e in _fields.entries) e.key: e.value.text.trim(),
      }),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) showNotice(context, 'Profile saved');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.read<AuthController>().user?.email ?? '',
        style: const TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 16),
      for (final e in _fields.entries) ...[
        TextField(
          controller: e.value,
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          decoration: InputDecoration(labelText: _labels[e.key]),
        ),
        const SizedBox(height: 16),
      ],
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Saving…' : 'Save'),
      ),
    ],
  );
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm();

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final saved = await attempt(
      context,
      () => context.read<AuthController>().changePassword(
        _current.text,
        _next.text,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      _form.currentState!.reset();
      _current.clear();
      _next.clear();
      showNotice(context, 'Password changed');
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordField(controller: _current, label: 'Current password'),
        const SizedBox(height: 16),
        PasswordField(controller: _next, label: 'New password', isNew: true),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Change password'),
        ),
      ],
    ),
  );
}

class _DeleteAccount extends StatefulWidget {
  const _DeleteAccount();

  @override
  State<_DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<_DeleteAccount> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_busy || !_form.currentState!.validate()) return;
    final sure = await confirm(
      context,
      title: 'Delete your account?',
      message:
          'Your profile, every campaign and all donation records will be '
          'permanently deleted. This cannot be undone.',
      action: 'Delete everything',
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    await attempt(
      context,
      () => context.read<AuthController>().deleteAccount(_password.text),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Removes your profile, campaigns and donation records '
          'for good. Enter your password to continue.',
        ),
        const SizedBox(height: 16),
        PasswordField(controller: _password),
        const SizedBox(height: 16),
        OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: _busy ? null : _delete,
          child: Text(_busy ? 'Deleting…' : 'Delete account'),
        ),
      ],
    ),
  );
}
