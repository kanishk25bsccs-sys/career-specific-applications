import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/certificate_record.dart';

class CertificatePersistenceException implements Exception {
  const CertificatePersistenceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CertificateStore extends ChangeNotifier {
  CertificateStore()
      : _sampleCertificates =
            _createDemoCertificates(_dateOnly(DateTime.now()));

  static const _storageKey = 'saved_certificates_v1';

  final List<CertificateRecord> _sampleCertificates;
  final List<CertificateRecord> _savedCertificates = [];
  SharedPreferences? _preferences;
  bool _isLoaded = false;

  List<CertificateRecord> get certificates =>
      List<CertificateRecord>.unmodifiable([
        ..._sampleCertificates,
        ..._savedCertificates,
      ]);

  List<CertificateRecord> get savedCertificates =>
      List<CertificateRecord>.unmodifiable(_savedCertificates);

  bool isSavedCertificate(CertificateRecord certificate) =>
      _savedCertificates.any((saved) => identical(saved, certificate));

  Future<void> load() async {
    if (_isLoaded) {
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    final savedCertificates =
        encoded == null ? <CertificateRecord>[] : _decodeCertificates(encoded);

    _preferences = preferences;
    _savedCertificates.addAll(savedCertificates);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addCertificate(CertificateRecord certificate) async {
    final updatedCertificates = [..._savedCertificates, certificate];
    await _persist(updatedCertificates);
    _savedCertificates.add(certificate);
    notifyListeners();
  }

  Future<void> updateCertificate(
    CertificateRecord existing,
    CertificateRecord updated,
  ) async {
    final index = _savedCertificates.indexWhere(
      (certificate) => identical(certificate, existing),
    );
    if (index == -1) {
      throw StateError('Certificate is not saved in this store.');
    }

    final updatedCertificates = [..._savedCertificates]..[index] = updated;
    await _persist(updatedCertificates);
    _savedCertificates[index] = updated;
    notifyListeners();
  }

  Future<void> deleteCertificate(CertificateRecord certificate) async {
    final index = _savedCertificates.indexWhere(
      (saved) => identical(saved, certificate),
    );
    if (index == -1) {
      throw StateError('Certificate is not saved in this store.');
    }

    final updatedCertificates = [..._savedCertificates]..removeAt(index);
    await _persist(updatedCertificates);
    _savedCertificates.removeAt(index);
    notifyListeners();
  }

  Future<void> _persist(List<CertificateRecord> certificates) async {
    final preferences = _preferences;
    if (!_isLoaded || preferences == null) {
      throw StateError('Certificate storage has not been loaded.');
    }

    final encoded = jsonEncode(
      certificates.map((record) => record.toJson()).toList(),
    );

    try {
      final saved = await preferences.setString(_storageKey, encoded);
      if (!saved) {
        throw const CertificatePersistenceException(
          'Certificate changes could not be saved.',
        );
      }
    } on PlatformException catch (error) {
      throw CertificatePersistenceException(
        'Could not save certificate data: ${error.message ?? error.code}.',
      );
    } on MissingPluginException {
      throw const CertificatePersistenceException(
        'Certificate storage is unavailable on this platform.',
      );
    }
  }
}

List<CertificateRecord> _decodeCertificates(String encoded) {
  final decoded = jsonDecode(encoded);
  if (decoded is! List<dynamic>) {
    throw const FormatException('Saved certificate data must be a list.');
  }

  return decoded.map(CertificateRecord.fromJson).toList(growable: false);
}

List<CertificateRecord> _createDemoCertificates(DateTime today) {
  return [
    CertificateRecord(
      title: 'First Aid & CPR',
      issuer: 'Community Safety Institute',
      addedAt: today.subtract(const Duration(days: 4)),
      issuedAt: today.subtract(const Duration(days: 730)),
      expiresAt: today.add(const Duration(days: 12)),
    ),
    CertificateRecord(
      title: 'Project Management',
      issuer: 'Professional Skills Academy',
      addedAt: today.subtract(const Duration(days: 12)),
      issuedAt: today.subtract(const Duration(days: 400)),
      expiresAt: today.add(const Duration(days: 94)),
    ),
    CertificateRecord(
      title: 'Workplace Safety',
      issuer: 'Workplace Learning Center',
      addedAt: today.subtract(const Duration(days: 30)),
      issuedAt: today.subtract(const Duration(days: 373)),
      expiresAt: today.subtract(const Duration(days: 8)),
    ),
    CertificateRecord(
      title: 'Data Privacy Essentials',
      issuer: 'Digital Trust Institute',
      addedAt: today.subtract(const Duration(days: 2)),
      issuedAt: today.subtract(const Duration(days: 362)),
      expiresAt: today.add(const Duration(days: 3)),
    ),
    CertificateRecord(
      title: 'Cloud Fundamentals',
      issuer: 'Cloud Skills Network',
      addedAt: today.subtract(const Duration(days: 18)),
      issuedAt: today.subtract(const Duration(days: 180)),
      expiresAt: today.add(const Duration(days: 185)),
    ),
    CertificateRecord(
      title: 'Customer Service Excellence',
      issuer: 'Service Training Group',
      addedAt: today.subtract(const Duration(days: 50)),
      issuedAt: today.subtract(const Duration(days: 15)),
      expiresAt: today.add(const Duration(days: 365)),
    ),
    CertificateRecord(
      title: 'Emergency Response',
      issuer: 'Community Safety Institute',
      addedAt: today.subtract(const Duration(days: 60)),
      issuedAt: today.subtract(const Duration(days: 408)),
      expiresAt: today.subtract(const Duration(days: 43)),
    ),
  ];
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
