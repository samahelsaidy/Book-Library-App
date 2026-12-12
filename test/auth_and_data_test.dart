import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:book_tracker/providers/auth_provider.dart';
import 'package:book_tracker/providers/user_data_provider.dart';
import 'package:book_tracker/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // A fake device storage, empty for every test.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('AuthService', () {
    test('register then login works', () async {
      final service = AuthService();
      await service.register(name: 'Ann', email: 'Ann@Test.com', password: 'password1');

      final user = await service.login(email: 'ann@test.com', password: 'password1');
      expect(user.name, 'Ann');
    });

    test('correct email + wrong password is rejected', () async {
      final service = AuthService();
      await service.register(name: 'Ann', email: 'ann@test.com', password: 'password1');

      expect(
        () => service.login(email: 'ann@test.com', password: 'wrong-password'),
        throwsA(isA<AuthException>()),
      );
    });

    test('unregistered email is rejected', () async {
      final service = AuthService();

      expect(
        () => service.login(email: 'nobody@test.com', password: 'password1'),
        throwsA(isA<AuthException>()),
      );
    });

    test('duplicate email is rejected (case-insensitive)', () async {
      final service = AuthService();
      await service.register(name: 'Ann', email: 'ann@test.com', password: 'password1');

      expect(
        () => service.register(name: 'Other', email: 'ANN@test.COM', password: 'password2'),
        throwsA(isA<AuthException>()),
      );
    });

    test('every account gets a different id', () async {
      final service = AuthService();
      final a = await service.register(name: 'A', email: 'a@test.com', password: 'password1');
      final b = await service.register(name: 'B', email: 'b@test.com', password: 'password1');

      expect(a.id, isNot(b.id));
    });
  });

  group('Account separation', () {
    Future<void> registerAndLogin(ProviderContainer container, String name, String email) async {
      final auth = container.read(authProvider.notifier);
      await auth.register(name, email, 'password123');
      await auth.login(email, 'password123');
      await container.read(userDataProvider.future);
    }

    test('each user keeps only their own favorites', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final auth = container.read(authProvider.notifier);

      // User A adds a favorite.
      await registerAndLogin(container, 'Ann', 'ann@test.com');
      await container.read(userDataProvider.notifier).toggleFavorite('book-1');
      expect(container.read(currentUserDataProvider).favoriteIds.length, 1);

      // Logout clears the user-specific state.
      await auth.logout();
      await container.read(userDataProvider.future);
      expect(container.read(currentUserDataProvider).favoriteIds, isEmpty);

      // User B starts empty and adds a different favorite.
      await registerAndLogin(container, 'Ben', 'ben@test.com');
      expect(container.read(currentUserDataProvider).favoriteIds, isEmpty);
      await container.read(userDataProvider.notifier).toggleFavorite('book-2');
      await container.read(userDataProvider.notifier).toggleFavorite('book-3');

      // Back to A: unchanged, and no favorites from B.
      await auth.logout();
      await auth.login('ann@test.com', 'password123');
      await container.read(userDataProvider.future);
      final ann = container.read(currentUserDataProvider);
      expect(ann.favoriteIds, {'book-1'});

      // Back to B: unchanged.
      await auth.logout();
      await auth.login('ben@test.com', 'password123');
      await container.read(userDataProvider.future);
      final ben = container.read(currentUserDataProvider);
      expect(ben.favoriteIds, {'book-2', 'book-3'});
    });

    test('saved session and data survive an app restart', () async {
      final first = ProviderContainer();
      await registerAndLogin(first, 'Ann', 'ann@test.com');
      await first.read(userDataProvider.notifier).toggleFavorite('book-1');
      await first.read(userDataProvider.notifier).toggleFavorite('book-9');
      first.dispose();

      // "Restart": a new container, same storage.
      final savedUser = await loadSavedSession();
      expect(savedUser?.email, 'ann@test.com');

      final second = ProviderContainer(
        overrides: [initialUserProvider.overrideWithValue(savedUser)],
      );
      addTearDown(second.dispose);
      await second.read(userDataProvider.future);

      final data = second.read(currentUserDataProvider);
      expect(data.favoriteIds, {'book-1', 'book-9'});
    });

    test('after logout there is no saved session', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await registerAndLogin(container, 'Ann', 'ann@test.com');
      await container.read(authProvider.notifier).logout();

      expect(container.read(authProvider), isNull);
      expect(await loadSavedSession(), isNull);
    });
  });
}
