import 'dart:math';

import 'package:flutter/foundation.dart';

enum DemoAuthResult {
  authenticated,
  emailAlreadyRegistered,
  invalidCredentials,
  profileIdUnavailable,
}

class DemoUser {
  const DemoUser({
    required this.name,
    required this.email,
    required this.credentialProfileId,
  });

  final String name;
  final String email;
  final String credentialProfileId;
}

class DemoAuthService extends ChangeNotifier {
  final Map<String, _DemoAccount> _accounts = {};
  DemoUser? _currentUser;

  DemoUser? get currentUser => _currentUser;

  DemoAuthResult register({
    required String name,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      return DemoAuthResult.emailAlreadyRegistered;
    }

    late final String credentialProfileId;
    try {
      credentialProfileId = _createCredentialProfileId();
    } on UnsupportedError {
      return DemoAuthResult.profileIdUnavailable;
    }

    final user = DemoUser(
      name: name.trim(),
      email: normalizedEmail,
      credentialProfileId: credentialProfileId,
    );
    _accounts[normalizedEmail] = _DemoAccount(
      user: user,
      password: password,
    );
    _currentUser = user;
    notifyListeners();
    return DemoAuthResult.authenticated;
  }

  String _createCredentialProfileId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
    final uuid =
        '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
    return 'CSA-$uuid';
  }

  DemoAuthResult signIn({
    required String email,
    required String password,
  }) {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      return DemoAuthResult.invalidCredentials;
    }

    _currentUser = account.user;
    notifyListeners();
    return DemoAuthResult.authenticated;
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }
}

class _DemoAccount {
  const _DemoAccount({required this.user, required this.password});

  final DemoUser user;
  final String password;
}
