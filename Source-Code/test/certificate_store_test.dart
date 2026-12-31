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

  test('Edits to a saved certificate persist and retain its added date',
      () async {
    final addedAt = DateTime(2026, 12, 30);
    final original = CertificateRecord(
      title: 'Original Certificate',
      issuer: 'Original Institute',
      addedAt: addedAt,
      issuedAt: DateTime(2026, 1, 10),
      expiresAt: DateTime(2027, 1, 10),
    );
    final store = CertificateStore();
    await store.load();
    await store.addCertificate(original);

    final edited = CertificateRecord(
      title: 'Updated Certificate',
      issuer: 'Updated Institute',
      addedAt: addedAt,
      issuedAt: DateTime(2026, 2, 10),
      expiresAt: DateTime(2028, 2, 10),
    );
    await store.updateCertificate(original, edited);
    expect(store.isSavedCertificate(edited), isTrue);
    store.dispose();

    final restoredStore = CertificateStore();
    await restoredStore.load();
    final restored = restoredStore.certificates.singleWhere(
      (certificate) => certificate.title == 'Updated Certificate',
    );

    expect(restored.issuer, 'Updated Institute');
    expect(restored.addedAt, addedAt);
    expect(restored.issuedAt, edited.issuedAt);
    expect(restored.expiresAt, edited.expiresAt);
    expect(
      restoredStore.certificates.where(
        (certificate) => certificate.title == 'Original Certificate',
      ),
      isEmpty,
    );
    restoredStore.dispose();
  });

  test('Deleting a saved certificate persists without removing samples',
      () async {
    final certificate = CertificateRecord(
      title: 'Certificate to Delete',
      issuer: 'Example Institute',
      addedAt: DateTime(2026, 12, 31),
      issuedAt: DateTime(2026, 1, 10),
      expiresAt: DateTime(2027, 1, 10),
    );
    final store = CertificateStore();
    await store.load();
    await store.addCertificate(certificate);

    await store.deleteCertificate(certificate);
    expect(store.isSavedCertificate(certificate), isFalse);
    store.dispose();

    final restoredStore = CertificateStore();
    await restoredStore.load();
    expect(restoredStore.certificates, hasLength(7));
    expect(
      restoredStore.certificates.where(
        (saved) => saved.title == 'Certificate to Delete',
      ),
      isEmpty,
    );
    restoredStore.dispose();
  });
}
