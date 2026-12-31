import 'package:carrear_specific_applications/models/certificate_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Certificate summary handles expiration boundaries', () {
    final today = DateTime(2026, 12, 31);
    final records = [
      CertificateRecord(
        title: 'Expired',
        issuer: 'Issuer',
        addedAt: today,
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today.subtract(const Duration(days: 1)),
      ),
      CertificateRecord(
        title: 'Expires today',
        issuer: 'Issuer',
        addedAt: today,
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today,
      ),
      CertificateRecord(
        title: 'Expires in 30 days',
        issuer: 'Issuer',
        addedAt: today,
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today.add(const Duration(days: 30)),
      ),
      CertificateRecord(
        title: 'Expires in 31 days',
        issuer: 'Issuer',
        addedAt: today,
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today.add(const Duration(days: 31)),
      ),
    ];

    final summary = CertificateSummary.fromRecords(records, today: today);

    expect(summary.total, 4);
    expect(summary.active, 3);
    expect(summary.expired, 1);
    expect(summary.expiringSoon, 2);
    expect(
      records.map((record) => record.statusOn(today)),
      [
        CertificateStatus.expired,
        CertificateStatus.expiringSoon,
        CertificateStatus.expiringSoon,
        CertificateStatus.active,
      ],
    );
  });

  test('Recently added certificates are newest first and limited', () {
    final today = DateTime(2026, 12, 31);
    final records = [
      CertificateRecord(
        title: 'Older',
        issuer: 'Issuer',
        addedAt: today.subtract(const Duration(days: 5)),
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today.add(const Duration(days: 100)),
      ),
      CertificateRecord(
        title: 'Newest',
        issuer: 'Issuer',
        addedAt: today,
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today.add(const Duration(days: 100)),
      ),
      CertificateRecord(
        title: 'Middle',
        issuer: 'Issuer',
        addedAt: today.subtract(const Duration(days: 2)),
        issuedAt: today.subtract(const Duration(days: 365)),
        expiresAt: today.add(const Duration(days: 100)),
      ),
    ];

    final recent = recentlyAddedCertificates(records, limit: 2);

    expect(recent.map((record) => record.title), ['Newest', 'Middle']);
  });
}
