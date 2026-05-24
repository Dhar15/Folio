import '../../models/search_result.dart';
import 'open_library_service.dart';
import 'google_books_service.dart';

class BookSearchService {
  final _ol = OpenLibraryService();
  final _gb = GoogleBooksService();

  Future<List<SearchResult>> search(String query) async {
    final results = await Future.wait([
      _ol.search(query).catchError((_) => <SearchResult>[]),
      _gb.search(query).catchError((_) => <SearchResult>[]),
    ]);

    final olBooks = results[0];
    final gbBooks = results[1];

    // Enrich OL results with GB data where fields are missing
    final merged = olBooks.map((olBook) {
      final match = gbBooks.firstWhere(
        (gb) =>
            gb.title.toLowerCase() == olBook.title.toLowerCase() ||
            (olBook.isbn.isNotEmpty && gb.isbn == olBook.isbn),
        orElse: () => SearchResult(
          olKey: '', gbId: '', title: '', author: '', cover: '',
          year: '', isbn: '', genres: [], description: '', pages: 0,
        ),
      );

      return olBook.copyWith(
        gbId:        match.gbId.isNotEmpty ? match.gbId : olBook.gbId,
        description: olBook.description.isNotEmpty ? olBook.description : match.description,
        cover:       olBook.cover.isNotEmpty       ? olBook.cover       : match.cover,
        genres:      olBook.genres.isNotEmpty      ? olBook.genres      : match.genres,
        pages:       olBook.pages > 0              ? olBook.pages       : match.pages,
      );
    }).toList();

    // Append GB-only results not already in OL
    final olTitles = olBooks.map((b) => b.title.toLowerCase()).toSet();
    final extras   = gbBooks.where((gb) => !olTitles.contains(gb.title.toLowerCase()));
    merged.addAll(extras);

    return merged.where((r) => r.title.isNotEmpty).toList();
  }
}
