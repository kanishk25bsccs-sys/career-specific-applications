import 'package:flutter/foundation.dart';

enum DemoAuthResult {
  authenticated,
  emailAlreadyRegistered,
  invalidCredentials,
}

class DemoUser {
  const DemoUser({required this.name, required this.email});

  final String name;
  final String email;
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

    final user = DemoUser(
      name: name.trim(),
      email: normalizedEmail,
    );
    _accounts[normalizedEmail] = _DemoAccount(
      user: user,
      password: password,
    );
    _currentUser = user;
    notifyListeners();
    return DemoAuthResult.authenticated;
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
