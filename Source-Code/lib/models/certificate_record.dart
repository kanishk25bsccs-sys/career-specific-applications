enum CertificateStatus { active, expiringSoon, expired }

class CertificateRecord {
  const CertificateRecord({
    required this.title,
    required this.issuer,
    required this.addedAt,
    required this.issuedAt,
    required this.expiresAt,
  });

  final String title;
  final String issuer;
  final DateTime addedAt;
  final DateTime issuedAt;
  final DateTime expiresAt;

  CertificateStatus statusOn(DateTime today) {
    final todayOnly = DateTime(today.year, today.month, today.day);
    final expiryDate = DateTime(
      expiresAt.year,
      expiresAt.month,
      expiresAt.day,
    );

    if (expiryDate.isBefore(todayOnly)) {
      return CertificateStatus.expired;
    }
    if (!expiryDate.isAfter(
      todayOnly.add(const Duration(days: CertificateSummary.expiringSoonDays)),
    )) {
      return CertificateStatus.expiringSoon;
    }
    return CertificateStatus.active;
  }

  Map<String, Object> toJson() {
    return {
      'title': title,
      'issuer': issuer,
      'addedAt': addedAt.toIso8601String(),
      'issuedAt': issuedAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  factory CertificateRecord.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved certificate must be an object.');
    }

    final title = value['title'];
    final issuer = value['issuer'];
    if (title is! String || issuer is! String) {
      throw const FormatException(
        'Saved certificate is missing its name or issuer.',
      );
    }

    return CertificateRecord(
      title: title,
      issuer: issuer,
      addedAt: _parseDate(value['addedAt'], 'addedAt'),
      issuedAt: _parseDate(value['issuedAt'], 'issuedAt'),
      expiresAt: _parseDate(value['expiresAt'], 'expiresAt'),
    );
  }
}

DateTime _parseDate(Object? value, String field) {
  if (value is! String) {
    throw FormatException('Saved certificate has an invalid $field date.');
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    throw FormatException('Saved certificate has an invalid $field date.');
  }
  return parsed;
}

List<CertificateRecord> recentlyAddedCertificates(
  Iterable<CertificateRecord> records, {
  int limit = 3,
}) {
  if (limit <= 0) {
    return const [];
  }

  final newestFirst = records.toList()
    ..sort((first, second) => second.addedAt.compareTo(first.addedAt));
  return newestFirst.take(limit).toList(growable: false);
}

class CertificateSummary {
  const CertificateSummary({
    required this.total,
    required this.active,
    required this.expired,
    required this.expiringSoon,
  });

  static const expiringSoonDays = 30;

  final int total;
  final int active;
  final int expired;
  final int expiringSoon;

  factory CertificateSummary.fromRecords(
    Iterable<CertificateRecord> records, {
    required DateTime today,
  }) {
    final todayOnly = DateTime(today.year, today.month, today.day);
    var active = 0;
    var expired = 0;
    var expiringSoon = 0;
    var total = 0;

    for (final record in records) {
      total++;
      final status = record.statusOn(todayOnly);
      if (status == CertificateStatus.expired) {
        expired++;
      } else {
        active++;
        if (status == CertificateStatus.expiringSoon) {
          expiringSoon++;
        }
      }
    }

    return CertificateSummary(
      total: total,
      active: active,
      expired: expired,
      expiringSoon: expiringSoon,
    );
  }
}
