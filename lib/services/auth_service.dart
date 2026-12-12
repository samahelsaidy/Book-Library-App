import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_account.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

// Saves accounts and the current session on the device.
// This is a LOCAL EDUCATIONAL login. It is not real security.
class AuthService {
  static const _accountsKey = 'accounts';
  static const _sessionKey = 'currentUserId';

  final SharedPreferencesAsync _prefs;

  AuthService({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  Future<List<UserAccount>> _loadAccounts() async {
    final text = await _prefs.getString(_accountsKey);
    if (text == null) return [];

    final list = jsonDecode(text) as List;
    return list
        .map((item) => UserAccount.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveAccounts(List<UserAccount> accounts) {
    final text = jsonEncode(accounts.map((a) => a.toJson()).toList());
    return _prefs.setString(_accountsKey, text);
  }

  // Creates an account. Does NOT log the user in.
  Future<UserAccount> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final accounts = await _loadAccounts();
    final cleanEmail = email.trim().toLowerCase();

    if (accounts.any((account) => account.email == cleanEmail)) {
      throw const AuthException(
        'This email is already registered. Please log in instead.',
      );
    }

    final account = UserAccount(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: cleanEmail,
      password: password,
    );

    await _saveAccounts([...accounts, account]);
    return account;
  }

  // Checks BOTH email and password. Never accepts the email alone.
  Future<UserAccount> login({
    required String email,
    required String password,
  }) async {
    final accounts = await _loadAccounts();
    final cleanEmail = email.trim().toLowerCase();

    UserAccount? account;
    for (final item in accounts) {
      if (item.email == cleanEmail) account = item;
    }

    if (account == null) {
      throw const AuthException('No account found with this email.');
    }
    if (account.password != password) {
      throw const AuthException('Incorrect password.');
    }

    await _prefs.setString(_sessionKey, account.id);
    return account;
  }

  // Used when the app starts: who was logged in last time?
  Future<UserAccount?> getSessionUser() async {
    final userId = await _prefs.getString(_sessionKey);
    if (userId == null) return null;

    final accounts = await _loadAccounts();
    for (final account in accounts) {
      if (account.id == userId) return account;
    }
    return null;
  }

  // Ends the session. The account and its data stay saved.
  Future<void> logout() => _prefs.remove(_sessionKey);
}
