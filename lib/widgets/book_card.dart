import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book.dart';
import '../providers/user_data_provider.dart';

// Waits for a save and shows a SnackBar if it failed.
Future<void> runUserDataAction(BuildContext context, Future<bool> action) async {
  final messenger = ScaffoldMessenger.of(context);
  final saved = await action;

  if (!saved) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not save your change. Try again.')),
    );
  }
}

// A book in a grid: cover, favorite heart, title, author and rating.
// The heart state comes from the current user's data (not from the book).
class BookCard extends ConsumerWidget {
  final Book book;

  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final data = ref.watch(currentUserDataProvider);
    final isFavorite = data.favoriteIds.contains(book.id);
    final rating = book.rating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: BookCover(book: book)),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  style: IconButton.styleFrom(backgroundColor: Colors.white70),
                  onPressed: () => runUserDataAction(
                    context,
                    ref.read(userDataProvider.notifier).toggleFavorite(book.id),
                  ),
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          book.author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall,
        ),
        // The row keeps its height even without a rating, so cards align.
        SizedBox(
          height: 16,
          child: rating == null
              ? null
              : Row(
                  children: [
                    Icon(Icons.star, size: 13, color: Colors.amber.shade700),
                    const SizedBox(width: 2),
                    Text(
                      rating.toStringAsFixed(1),
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

// Cover image from the API. Shows a spinner while loading and a colored
// fallback (with the title) when there is no cover or it fails to load.
class BookCover extends StatelessWidget {
  final Book book;

  const BookCover({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final url = book.coverUrl;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: url == null
            ? _FallbackCover(book: book)
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const ColoredBox(
                    color: Colors.black12,
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return _FallbackCover(book: book);
                },
              ),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  final Book book;

  const _FallbackCover({required this.book});

  static const _colors = [
    Color(0xFF5B7340),
    Color(0xFF8C4A3B),
    Color(0xFF3F6C8C),
    Color(0xFF6B4E8C),
    Color(0xFFB5832B),
    Color(0xFF2F5D5A),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _colors[book.title.length % _colors.length],
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Center(
          child: Text(
            book.title,
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ),
    );
  }
}
