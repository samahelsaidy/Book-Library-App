import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/book.dart';
import '../models/user_account.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/user_data_provider.dart';
import '../widgets/book_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/error_view.dart';
import '../widgets/statistic_card.dart';

// Home: the user's personal dashboard + the shared book catalog.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {

  final ScrollController _scrollController = ScrollController();

  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    // Start loading when 500 pixels remain.
    if (_scrollController.position.extentAfter < 500) {
      _loadMoreBooks();
    }
  }

  Future<void> _loadMoreBooks() async {
    final notifier = ref.read(booksProvider.notifier);

    if (_isLoadingMore ||
        notifier.isLoadingMore ||
        !notifier.hasMore) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    await notifier.loadMore();

    if (!mounted) return;

    setState(() {
      _isLoadingMore = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Do you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      // Ends the session and clears the current user from memory.
      await ref.read(authProvider.notifier).logout();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not log out. Try again.')),
      );
      return;
    }

    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: _buildAppBar(user),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar(UserAccount? user) {
    final theme = Theme.of(context);

    return AppBar(
      toolbarHeight: 68,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Book Library App',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Hello, ${user?.name ?? 'Reader'}!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge,
          ),
        ],
      ),
      actions: [
        Tooltip(
          message: user?.email ?? '',
          child: CircleAvatar(
            radius: 17,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Icon(Icons.person, size: 20, color: theme.colorScheme.primary),
          ),
        ),
        IconButton(
          onPressed: _logout,
          tooltip: 'Logout',
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  }

  Widget _buildBody() {
    final userDataAsync = ref.watch(userDataProvider);
    final booksAsync = ref.watch(booksProvider);

    // Wait for THIS user's data, so no other user's data is ever shown.
    if (userDataAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (userDataAsync.hasError) {
      return ErrorView(
        message: 'Could not load your library.',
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
        if (books.isEmpty) {
          return ErrorView(
            icon: Icons.menu_book_outlined,
            message: 'No books were found.',
            buttonLabel: 'Refresh',
            onRetry: () => ref.invalidate(booksProvider),
          );
        }
        return _buildContent(books);
      },
    );
  }

  Widget _buildContent(List<Book> books) {
    final favoriteCount = ref.watch(currentUserDataProvider).favoriteIds.length;

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 72,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            delegate: SliverChildListDelegate([
              StatisticCard(
                icon: Icons.favorite_border,
                value: favoriteCount,
                label: 'Favorites',
              ),
            ]),
          ),
        ),
        const _SectionTitle('Recommended Books'),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 130,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.48,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = books[index];
                return BookCard(key: ValueKey(book.id), book: book);
              },
              childCount: books.length,
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: _isLoadingMore
                  ? const CircularProgressIndicator()
                  : ref.read(booksProvider.notifier).loadMoreError != null
                  ? TextButton(
                onPressed: _loadMoreBooks,
                child: const Text('Retry loading books'),
              )
                  : ref.read(booksProvider.notifier).hasMore
                  ? const SizedBox(height: 20)
                  : const Text('No more books'),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      sliver: SliverToBoxAdapter(
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
