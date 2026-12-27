import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/platform/platform.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Frame shared by the pages an organizer works in.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.maxWidth = 1100,
    this.backTo,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final double maxWidth;
  final String? backTo;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Title(
      title: '$title · Charity Progress',
      color: AppColors.primary,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Semantics(
            button: true,
            child: InkWell(
              onTap: () => context.go(Routes.dashboard),
              child: const Brand(),
            ),
          ),
          actions: [
            if (auth.isSignedIn) const _AccountMenu(),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (backTo != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => context.go(backTo!),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Back'),
                      ),
                    ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (actions.isNotEmpty)
                        Wrap(spacing: 8, runSpacing: 8, children: actions),
                    ],
                  ),
                  const SizedBox(height: 24),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.volunteer_activism, color: AppColors.primary),
      SizedBox(width: 10),
      Text(
        'Charity Progress',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
    ],
  );
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu();

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'Account',
    icon: const Icon(Icons.account_circle_outlined),
    onSelected: (action) => action(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: () => context.go(Routes.dashboard),
        child: const Text('My campaigns'),
      ),
      PopupMenuItem(
        value: () => context.go(Routes.profile),
        child: const Text('Profile & security'),
      ),
      PopupMenuItem(
        value: () => openMarketingSite('/faq'),
        child: const Text('Help'),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: () => context.read<AuthController>().signOut(),
        child: const Text('Sign out'),
      ),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.title});
  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Semantics(
              header: true,
              child: Text(
                title!,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    ),
  );
}

/// Shown for empty, missing and failed states.
class Message extends StatelessWidget {
  const Message({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    ),
  );
}

class MessagePage extends StatelessWidget {
  const MessagePage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Message(
      icon: icon,
      title: title,
      message: message,
      action: OutlinedButton(
        onPressed: () => openMarketingSite('/'),
        child: const Text('Go to Charity Progress'),
      ),
    ),
  );
}

const loadFailed = Message(
  icon: Icons.cloud_off_outlined,
  title: 'Could not load this',
  message: 'Check your connection and reload the page.',
);

void showNotice(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          width: MediaQuery.sizeOf(context).width < 520 ? null : 480,
        ),
      );

/// Runs [action] and tells the user when it fails. Returns whether it worked.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } catch (e) {
    debugPrint('$e');
    if (context.mounted) {
      showNotice(
        context,
        e is UserFacingException
            ? e.message
            : 'That did not work. Check your connection and try again.',
      );
    }
    return false;
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
