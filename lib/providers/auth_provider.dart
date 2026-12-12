import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_account.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// Called once in main(): returns the user who was logged in last time.
Future<UserAccount?> loadSavedSession() async {
  try {
    return await AuthService().getSessionUser();
  } catch (_) {
    return null;
  }
}

// main() replaces this value with the saved session.
final initialUserProvider = Provider<UserAccount?>((ref) => null);

// The state is the logged-in user. null means nobody is logged in.
class AuthNotifier extends Notifier<UserAccount?> {
  @override
  UserAccount? build() => ref.read(initialUserProvider);

  // Throws AuthException when email or password is wrong.
  Future<void> login(String email, String password) async {
    final user = await ref
        .read(authServiceProvider)
        .login(email: email, password: password);
    state = user;
  }

  // Creates the account only. The user must log in afterwards.
  Future<void> register(String name, String email, String password) async {
    await ref
        .read(authServiceProvider)
        .register(name: name, email: email, password: password);
  }

  Future<void> logout() async {
    await ref.read(authServiceProvider).logout();
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserAccount?>(
  AuthNotifier.new,
);
