import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'models/certificate_record.dart';
import 'screens/certificates_screen.dart';
import 'screens/credential_profile_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_edit_screen.dart';
import 'screens/recruiter_demo_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/settings_screen.dart';
import 'services/app_settings_store.dart';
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
  final _settings = AppSettingsStore();
  late final CertificateReminderManager _reminderManager;
  Future<void>? _reminderInitialization;
  late Future<void> _appLoad;
  late Future<void> _settingsLoad;
  bool _settingsReady = false;

  @override
  void initState() {
    super.initState();
    _reminderManager =
        widget.reminderManager ?? CertificateReminderService();
    _certificates.addListener(_onCertificatesChanged);
    _settings.addListener(_onSettingsChanged);
    _appLoad = _loadAppData();
  }

  @override
  void dispose() {
    _certificates.removeListener(_onCertificatesChanged);
    _settings.removeListener(_onSettingsChanged);
    _auth.dispose();
    _certificates.dispose();
    _settings.dispose();
    super.dispose();
  }

  Future<void> _loadAppData() async {
    final certificateLoad = _certificates.load();
    _settingsLoad = _settings.load();
    await Future.wait<void>([certificateLoad, _settingsLoad]);
    _settingsReady = true;
    if (!kIsWeb) {
      unawaited(_syncReminders());
    }
  }

  void _onCertificatesChanged() {
    if (_settingsReady && !kIsWeb) {
      unawaited(_syncReminders());
    }
  }

  void _onSettingsChanged() {
    if (_settingsReady && !kIsWeb) {
      unawaited(_syncReminders());
    }
  }

  Future<void> _syncReminders() async {
    try {
      await _settingsLoad;
      try {
        _reminderInitialization ??= _reminderManager.initialize();
        await _reminderInitialization;
      } on CertificateReminderException {
        _reminderInitialization = null;
        rethrow;
      }

      final remindersEnabled = _settings.renewalRemindersEnabled;
      await _reminderManager.syncCertificates(
        remindersEnabled
            ? _certificates.savedCertificates
            : const <CertificateRecord>[],
        requestPermission: remindersEnabled,
      );
    } on AppSettingsPersistenceException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Carrear',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'SPECIFIC APPLICATIONS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          letterSpacing: 1.1,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('open-recruiter-demo'),
            tooltip: 'Recruiter demo',
            icon: const Icon(Icons.manage_search_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RecruiterDemoScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _appLoad,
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
                      'Could not load app data: '
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _appLoad = _loadAppData();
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
                  const ExploreScreen(),
                  _ProfileTab(auth: _auth, certificates: _certificates),
                  SettingsScreen(
                    settings: _settings,
                    auth: _auth,
                    onOpenProfile: () {
                      setState(() => _selectedIndex = 3);
                    },
                    onEditProfile: () {
                      final user = _auth.currentUser;
                      if (user != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProfileEditScreen(
                              auth: _auth,
                              user: user,
                            ),
                          ),
                        );
                      }
                    },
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
  const _ProfileTab({
    required this.auth,
    required this.certificates,
  });

  final DemoAuthService auth;
  final CertificateStore certificates;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        final user = auth.currentUser;
        if (user != null) {
          return CredentialProfileScreen(
            user: user,
            certificates: certificates.savedCertificates,
            onEditProfile: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileEditScreen(
                    auth: auth,
                    user: user,
                  ),
                ),
              );
            },
            onSignOut: auth.signOut,
          );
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
