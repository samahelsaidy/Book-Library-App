import 'package:dio/dio.dart';

import '../models/book.dart';
import 'api_exception.dart';

// The ONLY class that talks to the Open Library API.
// Widgets never use Dio directly.
class BookApiService {
  final Dio _dio;

  BookApiService(this._dio);

  // GET https://openlibrary.org/search.json?q=subject:fiction&...
  // One request returns the whole catalog (30 books), so no pagination.

  Future<List<Book>> getBooks({
    int offset = 0,
    int limit = 30,
  }) async {
    try {
      final response = await _dio.get(
        '/search.json',
        queryParameters: {
          'q': 'subject:fiction',
          'sort': 'editions',
          'limit': limit,
          'offset': offset,
          'fields':
          'key,title,author_name,cover_i,first_publish_year,ratings_average',
        },
      );

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw const ApiException('The server sent an unexpected answer.');
      }

      final docs = data['docs'] as List? ?? [];

      return docs
          .whereType<Map<String, dynamic>>()
          .where((doc) => doc['key'] != null)
          .map(Book.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException(_readError(e));
    }
  }


  String _readError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request took too long. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Check your network and try again.';
      case DioExceptionType.badResponse:
        return 'Server error (${e.response?.statusCode}). Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
