// A book from the Open Library API (shared by all users).
// It has NO user data (no isFavorite): favorites belong to each user.
class Book {
  final String id; // Open Library work key, e.g. "/works/OL45804W"
  final String title;
  final String author;
  final int? coverId;
  final int? year;
  final double? rating; // null when the API does not give a rating

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverId,
    this.year,
    this.rating,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final authors = json['author_name'] as List?;

    return Book(
      id: json['key'] as String,
      title: json['title'] as String? ?? 'Untitled',
      author: (authors != null && authors.isNotEmpty)
          ? authors.first.toString()
          : 'Unknown author',
      coverId: json['cover_i'] as int?,
      year: json['first_publish_year'] as int?,
      rating: (json['ratings_average'] as num?)?.toDouble(),
    );
  }

  // null when the book has no cover (the UI then shows a fallback cover).
  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
}
