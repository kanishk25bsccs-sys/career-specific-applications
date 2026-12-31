import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/app_settings_store.dart';
import '../services/demo_auth_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.settings,
    required this.auth,
    required this.onOpenProfile,
    required this.onEditProfile,
    super.key,
  });

  final AppSettingsStore settings;
  final DemoAuthService auth;
  final VoidCallback onOpenProfile;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final notificationsSupported =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return AnimatedBuilder(
          animation: auth,
          builder: (context, _) {
            final colors = Theme.of(context).colorScheme;
            final textTheme = Theme.of(context).textTheme;

            return SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Text(
                    'Settings',
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppTheme.deepGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Manage your reminders and account.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Notifications', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Card(
                    child: SwitchListTile(
                      key: const Key('renewal-reminders-toggle'),
                      value: settings.renewalRemindersEnabled,
                      onChanged: settings.isLoaded && notificationsSupported
                          ? (enabled) {
                              unawaited(
                                _saveNotificationPreference(
                                  context,
                                  enabled,
                                ),
                              );
                            }
                          : null,
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Renewal reminders'),
                      subtitle: const Text(
                        'Schedule one local reminder 30 days before expiry.',
                      ),
                    ),
                  ),
                  if (!notificationsSupported)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Local renewal reminders are available in the '
                        'Android and iOS apps.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text('Account', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(
                        auth.currentUser == null
                            ? 'Sign in or create a profile'
                            : 'Edit profile',
                      ),
                      subtitle: Text(
                        auth.currentUser == null
                            ? 'Manage your career profile'
                            : 'View and edit your profile',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: auth.currentUser == null
                          ? onOpenProfile
                          : onEditProfile,
                    ),
                  ),
                  if (auth.currentUser != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Sign out'),
                        onTap: () => _confirmSignOut(context),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text('About', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.workspace_premium_outlined),
                      title: Text('Career certificate tracker'),
                      subtitle: Text(
                        'Manage certificates and local renewal reminders.',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveNotificationPreference(
    BuildContext context,
    bool enabled,
  ) async {
    try {
      await settings.setRenewalRemindersEnabled(enabled);
    } on AppSettingsPersistenceException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in to your demo account later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) {
      auth.signOut();
    }
  }
}
