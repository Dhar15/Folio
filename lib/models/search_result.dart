class SearchResult {
  final String olKey;
  final String gbId;
  final String title;
  final String author;
  final String cover;
  final String year;
  final String isbn;
  final List<String> genres;
  final String description;
  final int pages;

  const SearchResult({
    required this.olKey,
    required this.gbId,
    required this.title,
    required this.author,
    required this.cover,
    required this.year,
    required this.isbn,
    required this.genres,
    required this.description,
    required this.pages,
  });

  SearchResult copyWith({
    String? olKey,
    String? gbId,
    String? title,
    String? author,
    String? cover,
    String? year,
    String? isbn,
    List<String>? genres,
    String? description,
    int? pages,
  }) =>
      SearchResult(
        olKey: olKey ?? this.olKey,
        gbId: gbId ?? this.gbId,
        title: title ?? this.title,
        author: author ?? this.author,
        cover: cover ?? this.cover,
        year: year ?? this.year,
        isbn: isbn ?? this.isbn,
        genres: genres ?? this.genres,
        description: description ?? this.description,
        pages: pages ?? this.pages,
      );

  bool isSameBook(String otherTitle, String otherAuthor) =>
      title.toLowerCase() == otherTitle.toLowerCase() &&
      author.toLowerCase() == otherAuthor.toLowerCase();
}
