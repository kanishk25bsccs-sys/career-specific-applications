import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsPersistenceException implements Exception {
  const AppSettingsPersistenceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AppSettingsStore extends ChangeNotifier {
  static const _renewalRemindersKey = 'renewal_reminders_enabled_v1';

  SharedPreferences? _preferences;
  bool _isLoaded = false;
  bool _renewalRemindersEnabled = true;

  bool get isLoaded => _isLoaded;
  bool get renewalRemindersEnabled => _renewalRemindersEnabled;

  Future<void> load() async {
    if (_isLoaded) {
      return;
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      _renewalRemindersEnabled =
          preferences.getBool(_renewalRemindersKey) ?? true;
      _preferences = preferences;
      _isLoaded = true;
      notifyListeners();
    } on PlatformException catch (error) {
      throw AppSettingsPersistenceException(
        'Could not load app settings: ${error.message ?? error.code}.',
      );
    } on MissingPluginException {
      throw const AppSettingsPersistenceException(
        'App settings are unavailable on this platform.',
      );
    }
  }

  Future<void> setRenewalRemindersEnabled(bool enabled) async {
    final preferences = _preferences;
    if (!_isLoaded || preferences == null) {
      throw StateError('App settings have not been loaded.');
    }
    if (_renewalRemindersEnabled == enabled) {
      return;
    }

    try {
      final saved = await preferences.setBool(_renewalRemindersKey, enabled);
      if (!saved) {
        throw const AppSettingsPersistenceException(
          'The notification preference could not be saved.',
        );
      }
    } on AppSettingsPersistenceException {
      rethrow;
    } on PlatformException catch (error) {
      throw AppSettingsPersistenceException(
        'Could not save app settings: ${error.message ?? error.code}.',
      );
    } on MissingPluginException {
      throw const AppSettingsPersistenceException(
        'App settings are unavailable on this platform.',
      );
    }

    _renewalRemindersEnabled = enabled;
    notifyListeners();
  }
}
