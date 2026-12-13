import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book.dart';
import '../services/book_api_service.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: 'https://openlibrary.org',
      headers: {'User-Agent': 'BookLibraryApp/1.0 (university project)'},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
});

final bookApiServiceProvider = Provider<BookApiService>((ref) {
  return BookApiService(ref.watch(dioProvider));
});

// The shared catalog (same for every user).
// Handles loading / error / data. "retry: null" means: do not retry
// automatically, so the Retry button is shown right away.

class BooksNotifier extends AsyncNotifier<List<Book>> {
  int _offset = 0;
  bool hasMore = true;
  bool isLoadingMore = false;
  Object? loadMoreError;

  static const int _pageSize = 30;

  @override
  Future<List<Book>> build() async {
    _offset = 0;
    hasMore = true;
    isLoadingMore = false;
    loadMoreError = null;

    final books = await ref
        .read(bookApiServiceProvider)
        .getBooks(offset: 0, limit: _pageSize);

    _offset = books.length;
    hasMore = books.length == _pageSize;

    return books;
  }

  Future<void> loadMore() async {
    final currentBooks = state.asData?.value;

    if (currentBooks == null ||
        !hasMore ||
        isLoadingMore) {
      return;
    }

    isLoadingMore = true;
    loadMoreError = null;

    try {
      final newBooks = await ref
          .read(bookApiServiceProvider)
          .getBooks(
        offset: _offset,
        limit: _pageSize,
      );

      final existingIds = currentBooks.map((book) => book.id).toSet();

      final uniqueBooks = newBooks
          .where((book) => existingIds.add(book.id))
          .toList();

      state = AsyncData([
        ...currentBooks,
        ...uniqueBooks,
      ]);

      _offset += newBooks.length;
      hasMore = newBooks.length == _pageSize;
    } catch (error) {
      loadMoreError = error;
    } finally {
      isLoadingMore = false;
    }
  }
}

final booksProvider =
AsyncNotifierProvider<BooksNotifier, List<Book>>(
  BooksNotifier.new,
);

