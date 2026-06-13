import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/book.dart';
import '../models/search_result.dart';
import '../services/database_service.dart';
import '../services/api/book_search_service.dart';
import 'package:csv/csv.dart';

enum AddResult { added, duplicate }

class LibraryProvider extends ChangeNotifier {
  final _db   = DatabaseService.instance;
  final _uuid = const Uuid();
  bool   _enriching        = false;
  int    _enrichTotal      = 0;
  int    _enrichRemaining  = 0;

  bool get isEnriching       => _enriching;
  int  get enrichTotal       => _enrichTotal;
  int  get enrichRemaining   => _enrichRemaining;

  /// Estimated seconds remaining based on 2s per book
  int get enrichEtaSeconds   => (_enrichRemaining * 2);

  List<Book> _library  = [];
  List<Book> _wishlist = [];

  List<Book> get library  => _library;
  List<Book> get wishlist => _wishlist;

  /// Only books added in the last 14 days (both collections).
  /// Callers hide the section when this list is empty.
  List<Book> get recentlyAdded {
    final cutoff = DateTime.now().subtract(const Duration(days: 14));
    return [..._library, ..._wishlist]
        .where((b) => b.dateAdded.isAfter(cutoff))
        .toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  // ── Bootstrap ──────────────────────────────────────────────────────────────
  Future<void> init() async {
    _library  = await _db.getByCollection('library');
    _wishlist = await _db.getByCollection('wishlist');
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  bool _isDuplicate(String title, String author) {
    bool match(Book b) =>
        b.title.toLowerCase()  == title.toLowerCase() &&
        b.author.toLowerCase() == author.toLowerCase();
    return _library.any(match) || _wishlist.any(match);
  }

  Book _bookFromResult(SearchResult r, Collection col) => Book(
        id:          _uuid.v4(),
        olKey:       r.olKey,
        gbId:        r.gbId,
        title:       r.title,
        author:      r.author,
        cover:       r.cover,
        year:        r.year,
        isbn:        r.isbn,
        genres:      r.genres,
        description: r.description,
        pages:       r.pages,
        collection:  col,
        rating:      0,
        notes:       [],
        quotes:      [],
        dateAdded:   DateTime.now(),
      );

  // ── Actions ────────────────────────────────────────────────────────────────
  Future<AddResult> addToLibrary(SearchResult result) async {
    if (_isDuplicate(result.title, result.author)) return AddResult.duplicate;

    _wishlist.removeWhere((b) =>
        b.title.toLowerCase()  == result.title.toLowerCase() &&
        b.author.toLowerCase() == result.author.toLowerCase());

    final book = _bookFromResult(result, Collection.library);
    await _db.insertBook(book);
    _library.insert(0, book);
    notifyListeners();
    return AddResult.added;
  }

  Future<AddResult> addToWishlist(SearchResult result) async {
    if (_isDuplicate(result.title, result.author)) return AddResult.duplicate;

    final book = _bookFromResult(result, Collection.wishlist);
    await _db.insertBook(book);
    _wishlist.insert(0, book);
    notifyListeners();
    return AddResult.added;
  }

  Future<Book> moveToLibrary(Book book) async {
    final moved = book.copyWith(
      collection: Collection.library,
      dateAdded:  DateTime.now(),
    );
    await _db.updateBook(moved);
    _wishlist.removeWhere((b) => b.id == book.id);
    _library.insert(0, moved);
    notifyListeners();
    return moved;
  }

  Future<void> updateBook(Book updated) async {
    await _db.updateBook(updated);
    if (updated.collection == Collection.library) {
      final idx = _library.indexWhere((b) => b.id == updated.id);
      if (idx != -1) _library[idx] = updated;
    } else {
      final idx = _wishlist.indexWhere((b) => b.id == updated.id);
      if (idx != -1) _wishlist[idx] = updated;
    }
    notifyListeners();
  }

  Future<void> removeBook(Book book) async {
    await _db.deleteBook(book.id);
    _library.removeWhere((b)  => b.id == book.id);
    _wishlist.removeWhere((b) => b.id == book.id);
    notifyListeners();
  }

  /// Bulk-imports a list of title+author pairs directly into the library
  /// without API calls. Covers and metadata load lazily when user opens each book.
  /// Returns the count of books actually inserted (duplicates are skipped).
  Future<int> bulkImport(List<({String title, String author})> entries) async {
    int inserted = 0;
    final newBooks = <Book>[];

    for (final entry in entries) {
      if (_isDuplicate(entry.title, entry.author)) continue;
      final book = Book(
        id:          _uuid.v4(),
        olKey:       '',
        gbId:        '',
        title:       entry.title,
        author:      entry.author,
        cover:       '',
        year:        '',
        isbn:        '',
        genres:      [],
        description: '',
        pages:       0,
        collection:  Collection.library,
        rating:      0,
        notes:       [],
        quotes:      [],
        dateAdded:   DateTime.now(),
      );
      await _db.insertBook(book);
      _library.insert(0, book);
      newBooks.add(book);
      inserted++;
    }

    notifyListeners();

    // Kick off background enrichment for all newly inserted books
    if (newBooks.isNotEmpty) _enrichBooks(newBooks);

    return inserted;
  }

  /// Exports library + wishlist to a CSV file in the app's documents directory.
  /// Returns the file path on success.
  String exportToCsvString() {
    final rows = <List<dynamic>>[
      ['Title', 'Author', 'Collection', 'Rating', 'Start Date', 'Finish Date',
       'ISBN', 'Year', 'Genres', 'Notes', 'Quotes'],
    ];

    for (final book in [..._library, ..._wishlist]) {
      rows.add([
        book.title,
        book.author,
        book.collection.name,
        book.rating,
        book.startDate ?? '',
        book.finishDate ?? '',
        book.isbn,
        book.year,
        book.genres.join('; '),
        book.notes.map((n) => n.text).join(' | '),
        book.quotes.join(' | '),
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }

  Future<void> _enrichBooks(List<Book> books) async {
    _enriching       = true;
    _enrichTotal     = books.length;
    _enrichRemaining = books.length;
    notifyListeners();

    const batchSize = 3; // 3 parallel calls per batch, then a short pause

    for (int i = 0; i < books.length; i += batchSize) {
      final batch = books.skip(i).take(batchSize).toList();

      await Future.wait(batch.map((book) async {
        try {
          final results = await BookSearchService().search('${book.title} ${book.author}');
          if (results.isEmpty) return;

          final match = results.firstWhere(
            (r) => r.title.toLowerCase() == book.title.toLowerCase(),
            orElse: () => results.first,
          );

          final enriched = book.copyWith(
            cover:       match.cover.isNotEmpty       ? match.cover       : book.cover,
            description: match.description.isNotEmpty ? match.description : book.description,
            genres:      match.genres.isNotEmpty      ? match.genres      : book.genres,
            year:        match.year.isNotEmpty        ? match.year        : book.year,
            pages:       match.pages > 0              ? match.pages       : book.pages,
            isbn:        match.isbn.isNotEmpty        ? match.isbn        : book.isbn,
            olKey:       match.olKey.isNotEmpty       ? match.olKey       : book.olKey,
            gbId:        match.gbId.isNotEmpty        ? match.gbId        : book.gbId,
          );

          await _db.updateBook(enriched);
          final idx = _library.indexWhere((b) => b.id == enriched.id);
          if (idx != -1) _library[idx] = enriched;
        } catch (_) {
          // Skip silently — book stays with initials cover
        }
      }));

      _enrichRemaining = (_enrichRemaining - batch.length).clamp(0, _enrichTotal);
      notifyListeners();

      // Brief pause between batches to avoid rate limiting
      if (i + batchSize < books.length) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    _enriching   = false;
    _enrichTotal = 0;
    notifyListeners();
  }

  // ── Stats helpers ──────────────────────────────────────────────────────────
  int get booksReadThisYear {
    final year = DateTime.now().year;
    return _library.where((b) {
      if (b.finishDate == null || b.finishDate!.isEmpty) return false;
      return DateTime.tryParse(b.finishDate!)?.year == year;
    }).length;
  }

  int get uniqueAuthors => _library.map((b) => b.author.trim().toLowerCase()).toSet().length;

  /// Top authors by book count in library, up to 8.
  Map<String, int> get authorCounts {
    final map = <String, int>{};
    for (final book in _library) {
      final a = book.author.trim();
      if (a.isNotEmpty) map[a] = (map[a] ?? 0) + 1;
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(8));
  }

  Map<String, int> get genreCounts {
    final map = <String, int>{};
    for (final book in _library) {
      for (final genre in book.genres) {
        map[genre] = (map[genre] ?? 0) + 1;
      }
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(8));
  }

  /// Returns (label, count) for the last 12 months
  List<(String, int)> get monthlyAdditions {
    final now = DateTime.now();
    return List.generate(12, (i) {
      final date  = DateTime(now.year, now.month - (11 - i));
      final label = _monthLabel(date);
      final count = [..._library, ..._wishlist].where((b) {
        final d = b.dateAdded;
        return d.year == date.year && d.month == date.month;
      }).length;
      return (label, count);
    });
  }

  String _monthLabel(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[d.month - 1];
  }

  Future<void> clearAll() async {
    final db = await _db.database;
    await db.delete('books');
    _library  = [];
    _wishlist = [];
    notifyListeners();
  }
}
