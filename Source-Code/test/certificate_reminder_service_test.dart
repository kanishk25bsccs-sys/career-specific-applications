import 'package:carrear_specific_applications/models/certificate_record.dart';
import 'package:carrear_specific_applications/services/certificate_reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Renewal reminders are scheduled 30 days before expiry at 9 AM', () {
    final today = DateTime(2026, 12, 31);
    final certificate = CertificateRecord(
      title: 'Career Certification',
      issuer: 'Example Institute',
      addedAt: today,
      issuedAt: today.subtract(const Duration(days: 365)),
      expiresAt: today.add(const Duration(days: 31)),
    );

    expect(
      CertificateReminderService.reminderDateFor(
        certificate,
        today: today,
      ),
      DateTime(2027, 1, 1, 9),
    );
  });

  test('No 30-day reminder is scheduled after its reminder date has passed',
      () {
    final today = DateTime(2026, 12, 31);
    final certificate = CertificateRecord(
      title: 'Expiring Soon',
      issuer: 'Example Institute',
      addedAt: today,
      issuedAt: today.subtract(const Duration(days: 365)),
      expiresAt: today.add(const Duration(days: 30)),
    );

    expect(
      CertificateReminderService.reminderDateFor(
        certificate,
        today: today,
      ),
      isNull,
    );
  });
}
