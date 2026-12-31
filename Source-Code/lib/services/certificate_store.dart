import 'package:flutter/foundation.dart';

import '../models/certificate_record.dart';

class CertificateStore extends ChangeNotifier {
  CertificateStore()
      : _certificates = _createDemoCertificates(_dateOnly(DateTime.now()));

  final List<CertificateRecord> _certificates;

  List<CertificateRecord> get certificates =>
      List<CertificateRecord>.unmodifiable(_certificates);

  void addCertificate(CertificateRecord certificate) {
    _certificates.add(certificate);
    notifyListeners();
  }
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
