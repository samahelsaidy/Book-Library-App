import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/book_provider.dart';
import '../providers/user_data_provider.dart';
import '../widgets/book_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/error_view.dart';

// Favorites: the current user's favorite books (from the shared catalog).
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The Android back button goes to Home instead of closing the app.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Favorites')),
        bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
        body: _buildBody(context, ref),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final userDataAsync = ref.watch(userDataProvider);
    final booksAsync = ref.watch(booksProvider);

    if (userDataAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (userDataAsync.hasError) {
      return ErrorView(
        message: 'Could not load your favorites.',
        onRetry: () => ref.invalidate(userDataProvider),
      );
    }

    return booksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(booksProvider),
      ),
      data: (books) {
        final favoriteIds = ref.watch(currentUserDataProvider).favoriteIds;
        final favorites =
            books.where((book) => favoriteIds.contains(book.id)).toList();

        if (favorites.isEmpty) return const _EmptyFavorites();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                favorites.length == 1
                    ? '1 favorite book'
                    : '${favorites.length} favorite books',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: favorites.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 130,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.48,
                ),
                itemBuilder: (context, index) {
                  final book = favorites[index];
                  return BookCard(key: ValueKey(book.id), book: book);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 56,
              backgroundColor: theme.colorScheme.secondaryContainer,
              child: Icon(
                Icons.favorite_border,
                size: 56,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text('No Favorites Yet!', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              "You haven't added any books to your favorites.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 220,
              child: FilledButton(
                // Explore is not built yet, so this returns to Home.
                onPressed: () => context.go('/home'),
                child: const Text('Explore Books'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
