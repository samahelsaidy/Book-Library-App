import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_data.dart';
import '../services/user_data_service.dart';
import 'auth_provider.dart';

final userDataServiceProvider = Provider<UserDataService>((ref) {
  return UserDataService();
});

// Personal data (favorites) of the CURRENT user.
//
// build() watches authProvider. When the user changes (login / logout),
// Riverpod runs build() again and loads the NEW user's data. So data of
// the previous user can never stay on screen.
class UserDataNotifier extends AsyncNotifier<UserData> {
  @override
  Future<UserData> build() async {
    final user = ref.watch(authProvider);
    if (user == null) return UserData.empty;

    return ref.read(userDataServiceProvider).load(user.id);
  }

  Future<bool> toggleFavorite(String bookId) {
    return _update((data) {
      final favorites = {...data.favoriteIds};
      if (!favorites.remove(bookId)) favorites.add(bookId);
      return data.copyWith(favoriteIds: favorites);
    });
  }

  // Applies a change, updates the UI at once, then saves it.
  // Returns false when nothing could be saved.
  Future<bool> _update(UserData Function(UserData data) change) async {
    final user = ref.read(authProvider);

    // While the data is still loading it may belong to another user.
    if (user == null || state.isLoading || !state.hasValue) return false;

    final previous = state.requireValue;
    final updated = change(previous);
    state = AsyncData(updated);

    try {
      await ref.read(userDataServiceProvider).save(user.id, updated);
      return true;
    } catch (_) {
      final sameUser = ref.mounted && ref.read(authProvider)?.id == user.id;
      if (sameUser) state = AsyncData(previous);
      return false;
    }
  }
}

final userDataProvider = AsyncNotifierProvider<UserDataNotifier, UserData>(
  UserDataNotifier.new,
);

// A simple (non-async) view of the user's data. While loading it is empty.
final currentUserDataProvider = Provider<UserData>((ref) {
  return ref
      .watch(userDataProvider)
      .when(
        data: (data) => data,
        loading: () => UserData.empty,
        error: (error, stackTrace) => UserData.empty,
      );
});
