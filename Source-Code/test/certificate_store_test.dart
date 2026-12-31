import 'package:carrear_specific_applications/models/certificate_record.dart';
import 'package:carrear_specific_applications/services/certificate_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Certificate details persist and reload from shared preferences',
      () async {
    final issueDate = DateTime(2026, 1, 10);
    final expiryDate = DateTime(2027, 1, 10);
    final store = CertificateStore();
    await store.load();

    await store.addCertificate(
      CertificateRecord(
        title: 'Demo Certification',
        issuer: 'Example Institute',
        addedAt: DateTime(2026, 12, 31),
        issuedAt: issueDate,
        expiresAt: expiryDate,
      ),
    );
    store.dispose();

    final restoredStore = CertificateStore();
    await restoredStore.load();
    final restored = restoredStore.certificates.singleWhere(
      (certificate) => certificate.title == 'Demo Certification',
    );

    expect(restored.issuer, 'Example Institute');
    expect(restored.issuedAt, issueDate);
    expect(restored.expiresAt, expiryDate);
    restoredStore.dispose();
  });
}
