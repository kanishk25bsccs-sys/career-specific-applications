import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/certificates_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/registration_screen.dart';
import 'services/certificate_reminder_service.dart';
import 'services/certificate_store.dart';
import 'services/demo_auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/career_logo.dart';

class CareerApplicationsApp extends StatelessWidget {
  const CareerApplicationsApp({this.reminderManager, super.key});

  final CertificateReminderManager? reminderManager;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carrear Specific Applications',
      theme: AppTheme.light,
      home: _AppShell(reminderManager: reminderManager),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({this.reminderManager});

  final CertificateReminderManager? reminderManager;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _selectedIndex = 0;
  final _auth = DemoAuthService();
  final _certificates = CertificateStore();
  late final CertificateReminderManager _reminderManager;
  Future<void>? _reminderInitialization;
  late Future<void> _certificateLoad;

  @override
  void initState() {
    super.initState();
    _reminderManager =
        widget.reminderManager ?? CertificateReminderService();
    _certificates.addListener(_onCertificatesChanged);
    _certificateLoad = _certificates.load();
  }

  @override
  void dispose() {
    _certificates.removeListener(_onCertificatesChanged);
    _auth.dispose();
    _certificates.dispose();
    super.dispose();
  }

  void _onCertificatesChanged() {
    if (!kIsWeb) {
      unawaited(_syncReminders());
    }
  }

  Future<void> _syncReminders() async {
    try {
      try {
        _reminderInitialization ??= _reminderManager.initialize();
        await _reminderInitialization;
      } on CertificateReminderException {
        _reminderInitialization = null;
        rethrow;
      }

      await _reminderManager.syncCertificates(
        _certificates.savedCertificates,
        requestPermission: true,
      );
    } on CertificateReminderException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const CareerLogo(size: 44),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Carrear',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  'SPECIFIC APPLICATIONS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        letterSpacing: 1.1,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: FutureBuilder<void>(
        future: _certificateLoad,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load saved certificates: '
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _certificateLoad = _certificates.load();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return AnimatedBuilder(
            animation: _certificates,
            builder: (context, _) {
              return IndexedStack(
                index: _selectedIndex,
                children: [
                  DashboardScreen(store: _certificates),
                  CertificatesScreen(store: _certificates),
                  const _PlaceholderTab(
                    icon: Icons.explore_outlined,
                    title: 'Explore your options',
                    message: 'Discover career paths, skills, and opportunities.',
                  ),
                  _ProfileTab(auth: _auth),
                  const _PlaceholderTab(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    message: 'Your app preferences will appear here.',
                  ),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium),
            label: 'Certificates',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.auth});

  final DemoAuthService auth;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        final user = auth.currentUser;
        if (user != null) {
          return _SignedInProfile(user: user, onSignOut: auth.signOut);
        }

        return _PlaceholderTab(
          icon: Icons.person_outline,
          title: 'Your profile',
          message: 'Create a demo account or log in to view your profile.',
          actionLabel: 'Create account',
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RegistrationScreen(auth: auth),
              ),
            );
          },
          secondaryActionLabel: 'Log in',
          onSecondaryAction: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LoginScreen(auth: auth),
              ),
            );
          },
        );
      },
    );
  }
}

class _SignedInProfile extends StatelessWidget {
  const _SignedInProfile({required this.user, required this.onSignOut});

  final DemoUser user;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppTheme.softGreen,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  Icons.person_outline,
                  size: 40,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome, ${user.name}',
                style: textTheme.headlineSmall?.copyWith(
                  color: AppTheme.deepGreen,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                user.email,
                style: textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'Demo session. Your account is stored only in memory.',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final action = onAction;
    final label = actionLabel;
    final secondaryAction = onSecondaryAction;
    final secondaryLabel = secondaryActionLabel;

    return SafeArea(
      top: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppTheme.softGreen,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(icon, size: 40, color: colors.primary),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: textTheme.headlineSmall?.copyWith(
                  color: AppTheme.deepGreen,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              if ((action != null && label != null) ||
                  (secondaryAction != null && secondaryLabel != null)) ...[
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    if (action != null && label != null)
                      FilledButton.icon(
                        onPressed: action,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: Text(label),
                      ),
                    if (secondaryAction != null && secondaryLabel != null)
                      OutlinedButton.icon(
                        onPressed: secondaryAction,
                        icon: const Icon(Icons.login),
                        label: Text(secondaryLabel),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
