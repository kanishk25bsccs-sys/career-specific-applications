import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../models/certificate_record.dart';

abstract interface class CertificateReminderManager {
  Future<void> initialize();

  Future<void> syncCertificates(
    Iterable<CertificateRecord> certificates, {
    required bool requestPermission,
  });
}

class CertificateReminderException implements Exception {
  const CertificateReminderException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CertificateReminderService implements CertificateReminderManager {
  CertificateReminderService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'certificate_renewal_reminders';
  static const _channelName = 'Certificate renewal reminders';
  static const _channelDescription =
      'Reminders sent 30 days before a certificate expires.';

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void> _syncQueue = Future<void>.value();
  bool _initialized = false;

  @visibleForTesting
  static DateTime? reminderDateFor(
    CertificateRecord certificate, {
    required DateTime today,
  }) {
    final todayOnly = _dateOnly(today);
    if (certificate.statusOn(todayOnly) != CertificateStatus.active) {
      return null;
    }

    final expiry = _dateOnly(certificate.expiresAt);
    final reminder = expiry.subtract(
      const Duration(days: CertificateSummary.expiringSoonDays),
    );
    return DateTime(reminder.year, reminder.month, reminder.day, 9);
  }

  @override
  Future<void> initialize() async {
    if (kIsWeb) {
      _initialized = true;
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      throw const CertificateReminderException(
        'Certificate reminders are supported on Android and iOS.',
      );
    }

    try {
      timezone_data.initializeTimeZones();
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      final location =
          timezone.timeZoneDatabase.locations[localTimezone.identifier];
      if (location == null) {
        throw const CertificateReminderException(
          'The device time zone is not supported for certificate reminders.',
        );
      }
      timezone.setLocalLocation(location);

      final initialized = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/carrear_logo'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      if (initialized == null) {
        throw const CertificateReminderException(
          'Local notification service could not be initialized.',
        );
      }
      _initialized = true;
    } on CertificateReminderException {
      rethrow;
    } on PlatformException catch (error) {
      throw CertificateReminderException(
        'Could not initialize local reminders: '
        '${error.message ?? error.code}.',
      );
    } on MissingPluginException {
      throw const CertificateReminderException(
        'Local reminders are unavailable on this platform.',
      );
    } on ArgumentError catch (error) {
      throw CertificateReminderException(
        'Could not read the device time zone: $error.',
      );
    }
  }

  @override
  Future<void> syncCertificates(
    Iterable<CertificateRecord> certificates, {
    required bool requestPermission,
  }) {
    final snapshot = List<CertificateRecord>.unmodifiable(certificates);
    final sync = _syncQueue.then<void>(
      (_) => _sync(snapshot, requestPermission: requestPermission),
      onError: (Object _, StackTrace __) =>
          _sync(snapshot, requestPermission: requestPermission),
    );
    _syncQueue = sync;
    return sync;
  }

  Future<void> _sync(
    List<CertificateRecord> certificates, {
    required bool requestPermission,
  }) async {
    if (kIsWeb) {
      return;
    }
    if (!_initialized) {
      throw StateError('Certificate reminders have not been initialized.');
    }

    final today = _dateOnly(DateTime.now());
    final reminders = certificates
        .where(
          (certificate) =>
              certificate.statusOn(today) == CertificateStatus.active,
        )
        .toList(growable: false);

    try {
      await _plugin.cancelAll();
      if (reminders.isEmpty) {
        return;
      }

      final permissionGranted = await _hasPermission(
        requestPermission: requestPermission,
      );
      if (!permissionGranted) {
        throw const CertificateReminderException(
          'Enable notifications in system settings to receive renewal reminders.',
        );
      }

      for (var index = 0; index < reminders.length; index++) {
        final certificate = reminders[index];
        final reminderDate = reminderDateFor(
          certificate,
          today: today,
        );
        if (reminderDate == null) {
          continue;
        }
        final scheduledDate =
            timezone.TZDateTime.from(reminderDate, timezone.local);

        await _plugin.zonedSchedule(
          id: index + 1,
          title: 'Certificate renewal reminder',
          body: '${certificate.title} expires in 30 days. Plan your renewal.',
          scheduledDate: scheduledDate,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on CertificateReminderException {
      rethrow;
    } on PlatformException catch (error) {
      throw CertificateReminderException(
        'Could not schedule renewal reminders: '
        '${error.message ?? error.code}.',
      );
    } on MissingPluginException {
      throw const CertificateReminderException(
        'Local reminders are unavailable on this platform.',
      );
    }
  }

  Future<bool> _hasPermission({required bool requestPermission}) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) {
        throw const CertificateReminderException(
          'Android notification support is unavailable.',
        );
      }
      if (requestPermission) {
        return await android.requestNotificationsPermission() ?? false;
      }
      return await android.areNotificationsEnabled() ?? false;
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios == null) {
      throw const CertificateReminderException(
        'iOS notification support is unavailable.',
      );
    }
    if (requestPermission) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final permissions = await ios.checkPermissions();
    return permissions?.isEnabled ?? false;
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
