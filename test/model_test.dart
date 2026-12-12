import 'package:flutter_test/flutter_test.dart';

import 'package:book_tracker/models/book.dart';
import 'package:book_tracker/models/user_data.dart';
import 'package:book_tracker/utils/validators.dart';

void main() {
  group('Book.fromJson', () {
    test('reads an Open Library result', () {
      final book = Book.fromJson({
        'key': '/works/OL1W',
        'title': 'Dracula',
        'author_name': ['Bram Stoker'],
        'cover_i': 123,
        'first_publish_year': 1897,
        'ratings_average': 3.9,
      });

      expect(book.id, '/works/OL1W');
      expect(book.author, 'Bram Stoker');
      expect(book.rating, 3.9);
      expect(book.coverUrl, 'https://covers.openlibrary.org/b/id/123-M.jpg');
    });

    test('missing rating, author and cover stay empty (nothing invented)', () {
      final book = Book.fromJson({'key': '/works/OL2W', 'title': 'No Data'});

      expect(book.rating, isNull);
      expect(book.coverUrl, isNull);
      expect(book.author, 'Unknown author');
    });
  });

  group('UserData', () {
    test('JSON round trip keeps favorites', () {
      final data = const UserData().copyWith(favoriteIds: {'a', 'b'});
      final copy = UserData.fromJson(data.toJson());

      expect(copy.favoriteIds, {'a', 'b'});
    });

    test('old saved data with a "reading" key still loads', () {
      final data = UserData.fromJson({
        'favorites': ['a'],
        'reading': {'a': {'progress': 40}},
      });

      expect(data.favoriteIds, {'a'});
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
    });

    test('new password needs 8 characters', () {
      expect(Validators.newPassword('1234567'), isNotNull);
      expect(Validators.newPassword('12345678'), isNull);
    });

    test('confirm password must match', () {
      expect(Validators.confirmPassword('abc', 'abd'), isNotNull);
      expect(Validators.confirmPassword('abc', 'abc'), isNull);
    });
  });
}
