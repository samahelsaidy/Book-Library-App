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
final booksProvider = FutureProvider<List<Book>>(
  (ref) => ref.watch(bookApiServiceProvider).getBooks(),
  retry: (retryCount, error) => null,
);
