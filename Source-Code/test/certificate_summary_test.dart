import 'package:carrear_specific_applications/models/certificate_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Certificate summary handles expiration boundaries', () {
    final today = DateTime(2026, 12, 31);
    final records = [
      CertificateRecord(
        title: 'Expired',
        issuer: 'Issuer',
        expiresAt: today.subtract(const Duration(days: 1)),
      ),
      CertificateRecord(
        title: 'Expires today',
        issuer: 'Issuer',
        expiresAt: today,
      ),
      CertificateRecord(
        title: 'Expires in 30 days',
        issuer: 'Issuer',
        expiresAt: today.add(const Duration(days: 30)),
      ),
      CertificateRecord(
        title: 'Expires in 31 days',
        issuer: 'Issuer',
        expiresAt: today.add(const Duration(days: 31)),
      ),
    ];

    final summary = CertificateSummary.fromRecords(records, today: today);

    expect(summary.total, 4);
    expect(summary.active, 3);
    expect(summary.expired, 1);
    expect(summary.expiringSoon, 2);
  });
}
