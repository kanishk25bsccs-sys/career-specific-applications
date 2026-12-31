import 'package:carrear_specific_applications/app.dart';
import 'package:carrear_specific_applications/models/certificate_record.dart';
import 'package:carrear_specific_applications/services/certificate_reminder_service.dart';
import 'package:carrear_specific_applications/services/demo_auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Each registered profile receives a distinct unique ID', () {
    final auth = DemoAuthService();
    expect(
      auth.register(
        name: 'Riley',
        email: 'riley@example.com',
        password: 'demo-pass-123',
      ),
      DemoAuthResult.authenticated,
    );
    final firstProfileId = auth.currentUser!.credentialProfileId;

    auth.signOut();
    expect(
      auth.register(
        name: 'Jordan',
        email: 'jordan@example.com',
        password: 'demo-pass-123',
      ),
      DemoAuthResult.authenticated,
    );
    final secondProfileId = auth.currentUser!.credentialProfileId;

    expect(firstProfileId, isNot(secondProfileId));
    expect(
      firstProfileId,
      matches(
        RegExp(
          r'^CSA-[0-9A-F]{8}-[0-9A-F]{4}-4[0-9A-F]{3}-'
          r'[89AB][0-9A-F]{3}-[0-9A-F]{12}$',
        ),
      ),
    );
    auth.dispose();
  });

  testWidgets('App shows its green Material 3 theme and five destinations', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Certificate overview'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Expiring soon'), findsOneWidget);
    expect(find.text('Demo data'), findsOneWidget);
    expect(find.text('Expiring within 30 days'), findsOneWidget);
    expect(find.text('Recently added'), findsOneWidget);
    expect(find.text('Data Privacy Essentials'), findsNWidgets(2));
    expect(find.text('First Aid & CPR'), findsNWidgets(2));
    expect(find.text('Project Management'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Career growth logo'), findsWidgets);

    for (final label in [
      'Home',
      'Certificates',
      'Explore',
      'Profile',
      'Settings',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });

  testWidgets('Bottom navigation changes the visible section', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Certificates'));
    await tester.pumpAndSettle();
    expect(find.text('Your certificates'), findsOneWidget);
    expect(find.text('Add certificate'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore certificates'), findsOneWidget);
    for (final category in ['IT', 'Cloud', 'Cyber Security', 'Data Science']) {
      expect(find.text(category), findsOneWidget);
    }
    expect(
      find.text(
        'Select one or more interests to see recommended certificates.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('career-interest-it')));
    await tester.pumpAndSettle();
    expect(find.text('CompTIA A+'), findsOneWidget);
    expect(find.text('AWS Certified Cloud Practitioner'), findsNothing);

    await tester.tap(find.byKey(const Key('career-interest-cloud')));
    await tester.pumpAndSettle();
    expect(find.text('CompTIA A+'), findsOneWidget);
    expect(find.text('AWS Certified Cloud Practitioner'), findsOneWidget);

    await tester.tap(find.byKey(const Key('career-interest-it')));
    await tester.pumpAndSettle();
    expect(find.text('CompTIA A+'), findsNothing);
    expect(find.text('AWS Certified Cloud Practitioner'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Manage your reminders and account.'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Certificate overview'), findsOneWidget);
  });

  testWidgets('Settings persist the renewal reminder preference', (
    tester,
  ) async {
    final reminderManager = _FakeCertificateReminderManager();
    await _pumpApp(tester, reminderManager: reminderManager);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    final reminderSwitch = find.byKey(
      const Key('renewal-reminders-toggle'),
    );
    expect(tester.widget<SwitchListTile>(reminderSwitch).value, isTrue);

    await tester.tap(reminderSwitch);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(reminderSwitch).value, isFalse);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('renewal_reminders_enabled_v1'), isFalse);
    expect(reminderManager.syncHistory.last, isEmpty);
    expect(reminderManager.permissionHistory.last, isFalse);
  });

  testWidgets('Recruiter demo searches and displays candidate credentials', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('open-recruiter-demo')));
    await tester.pumpAndSettle();

    expect(find.text('Recruiter demo'), findsOneWidget);
    expect(find.textContaining('fictional demo data'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('recruiter-search')),
      'security+',
    );
    await tester.pumpAndSettle();
    expect(find.text('Morgan Patel'), findsOneWidget);
    expect(find.text('Alex Johnson'), findsNothing);

    await tester.tap(
      find.byKey(const Key('recruiter-candidate-DEMO-CAND-1003')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Candidate credentials'), findsOneWidget);
    expect(find.text('CompTIA Security+'), findsOneWidget);
    expect(find.text('Issuer: CompTIA'), findsOneWidget);
    expect(find.text('Demo · not verified'), findsWidgets);
  });

  testWidgets('Certificate list displays each expiry status', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Certificates'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('certificate-status-active')),
      findsWidgets,
    );
    expect(
      find.byKey(const Key('certificate-status-expiringSoon')),
      findsWidgets,
    );
    expect(
      find.byKey(const Key('certificate-status-expired')),
      findsWidgets,
    );
  });

  testWidgets(
    'Recommendation opens certification details with skills and benefits',
    (tester) async {
      await _pumpApp(tester);
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('career-interest-it')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CompTIA A+'));
      await tester.pumpAndSettle();

      expect(find.text('Certification details'), findsOneWidget);
      expect(find.text('CompTIA A+'), findsOneWidget);
      expect(find.text("Skills you'll develop"), findsOneWidget);
      expect(
        find.text('Hardware and peripheral troubleshooting'),
        findsOneWidget,
      );
      expect(find.text('Potential benefits'), findsOneWidget);
      expect(
        find.text('Demonstrate practical troubleshooting knowledge.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Certificate search matches name or issuing organization', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Certificates'));
    await tester.pumpAndSettle();

    final search = find.byKey(const Key('certificate-search'));
    await tester.enterText(search, 'project management');
    await tester.pumpAndSettle();
    expect(find.text('Project Management'), findsOneWidget);
    expect(find.text('First Aid & CPR'), findsNothing);

    await tester.enterText(search, 'digital trust');
    await tester.pumpAndSettle();
    expect(find.text('Data Privacy Essentials'), findsOneWidget);

    await tester.enterText(search, 'no matching certificate');
    await tester.pumpAndSettle();
    expect(find.text('No certificates found'), findsOneWidget);
  });

  testWidgets('Certificate status filters narrow the list', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Certificates'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('certificate-filter-expired')));
    await tester.pumpAndSettle();
    expect(find.text('Workplace Safety'), findsOneWidget);
    expect(find.text('Project Management'), findsNothing);

    await tester.tap(find.byKey(const Key('certificate-filter-active')));
    await tester.pumpAndSettle();
    expect(find.text('Project Management'), findsOneWidget);
    expect(find.text('Workplace Safety'), findsNothing);
  });

  testWidgets('Profile opens a validated registration form', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your career profile'), findsOneWidget);
    expect(find.byKey(const Key('registration-name')), findsOneWidget);
    expect(find.byKey(const Key('registration-email')), findsOneWidget);
    expect(find.byKey(const Key('registration-password')), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('registration-name')),
      'Riley',
    );
    await tester.enterText(
      find.byKey(const Key('registration-email')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const Key('registration-password')),
      'short',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });

  testWidgets(
    'Profile opens a login form with email and password validation',
    (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byKey(const Key('login-email')), findsOneWidget);
      expect(find.byKey(const Key('login-password')), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('login-email')), 'invalid');
      await tester.enterText(find.byKey(const Key('login-password')), 'x');
      await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Enter your password'), findsNothing);
    },
  );

  testWidgets('Registered demo account can sign in and sign out', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('registration-name')),
      'Riley',
    );
    await tester.enterText(
      find.byKey(const Key('registration-email')),
      'Riley@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('registration-password')),
      'demo-pass-123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Riley'), findsOneWidget);
    final profileId = tester.widget<SelectableText>(
      find.byKey(const Key('credential-profile-id')),
    );
    expect(
      profileId.data,
      matches(
        RegExp(
          r'^CSA-[0-9A-F]{8}-[0-9A-F]{4}-4[0-9A-F]{3}-'
          r'[89AB][0-9A-F]{3}-[0-9A-F]{12}$',
        ),
      ),
    );
    expect(find.byKey(const Key('share-credential-profile')), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-profile-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-edit-name')),
      'Riley Updated',
    );
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Riley Updated'), findsOneWidget);
    expect(
      tester
          .widget<SelectableText>(
            find.byKey(const Key('credential-profile-id')),
          )
          .data,
      profileId.data,
    );

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'RILEY@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'demo-pass-123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Riley Updated'), findsOneWidget);
    expect(
      tester
          .widget<SelectableText>(
            find.byKey(const Key('credential-profile-id')),
          )
          .data,
      profileId.data,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in or create a profile'), findsOneWidget);
  });

  testWidgets('Adding a certificate updates the list and dashboard', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Certificates'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Certificate actions'), findsNothing);
    await tester.tap(find.text('Add certificate'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('certificate-issue-date')), findsOneWidget);
    expect(find.byKey(const Key('certificate-expiry-date')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('certificate-title')),
      'Workplace First Aid',
    );
    await tester.enterText(
      find.byKey(const Key('certificate-issuer')),
      'Training Institute',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save certificate'));
    await tester.pumpAndSettle();

    expect(find.text('Workplace First Aid'), findsOneWidget);
    await tester.tap(find.byTooltip('Certificate actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit certificate'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('certificate-title')))
          .controller
          ?.text,
      'Workplace First Aid',
    );
    await tester.enterText(
      find.byKey(const Key('certificate-title')),
      'Renewed Workplace First Aid',
    );
    await tester.enterText(
      find.byKey(const Key('certificate-issuer')),
      'Updated Training Institute',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Renewed Workplace First Aid'), findsOneWidget);
    expect(find.text('Workplace First Aid'), findsNothing);

    await tester.tap(find.byTooltip('Certificate actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete certificate?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Renewed Workplace First Aid'), findsOneWidget);

    await tester.tap(find.byTooltip('Certificate actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Renewed Workplace First Aid'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Renewed Workplace First Aid'), findsNothing);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  _FakeCertificateReminderManager? reminderManager,
}) async {
  await tester.pumpWidget(
    CareerApplicationsApp(
      reminderManager:
          reminderManager ?? _FakeCertificateReminderManager(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeCertificateReminderManager implements CertificateReminderManager {
  final List<List<CertificateRecord>> syncHistory = [];
  final List<bool> permissionHistory = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> syncCertificates(
    Iterable<CertificateRecord> certificates, {
    required bool requestPermission,
  }) async {
    syncHistory.add(List<CertificateRecord>.unmodifiable(certificates));
    permissionHistory.add(requestPermission);
  }
}
