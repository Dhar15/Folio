import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';

class ImportResult {
  final List<({String title, String author})> books;
  final List<String> skipped;
  final String? error;

  const ImportResult({
    required this.books,
    required this.skipped,
    this.error,
  });
}

class ImportService {
  /// Opens file picker, parses CSV, returns clean title+author pairs.
  /// Skips rows that are blank, header-like, or missing a title.
  Future<ImportResult?> pickAndParse() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );

    if (result == null || result.files.single.path == null) return null;

    final file    = File(result.files.single.path!);
    final content = await file.readAsString();

    final rows = const CsvToListConverter(eol: '\n').convert(content);
    if (rows.isEmpty) return ImportResult(books: [], skipped: [], error: 'File is empty');

    final books   = <({String title, String author})>[];
    final skipped = <String>[];

    for (final row in rows) {
      if (row.isEmpty) continue;

      final title  = row[0].toString().trim();
      final author = row.length > 1 ? row[1].toString().trim() : '';

      // Skip blank rows
      if (title.isEmpty) continue;
      // Skip any row that looks like a header
      final lowerTitle = title.toLowerCase();
      if (lowerTitle == 'title' || lowerTitle == 'book' ||
          lowerTitle == 'book name' || lowerTitle == 'book title' ||
          lowerTitle == 'name') continue;

      if (title.isNotEmpty) {
        books.add((title: title, author: author.isEmpty ? 'Unknown Author' : author));
      } else {
        skipped.add(row.join(', '));
      }
    }

    return ImportResult(books: books, skipped: skipped);
  }
}