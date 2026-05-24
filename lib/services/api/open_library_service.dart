import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/search_result.dart';

class OpenLibraryService {
  static const _base = 'https://openlibrary.org/search.json';
  static const _fields =
      'key,title,author_name,cover_i,first_publish_year,isbn,subject,number_of_pages_median';

  Future<List<SearchResult>> search(String query) async {
    final uri = Uri.parse('$_base?q=${Uri.encodeComponent(query)}&limit=12&fields=$_fields');
    final res  = await http.get(uri);
    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final docs = (data['docs'] as List<dynamic>?) ?? [];
    return docs
        .map((d) => _normalize(d as Map<String, dynamic>))
        .where((r) => r.title.isNotEmpty)
        .toList();
  }

  SearchResult _normalize(Map<String, dynamic> doc) {
    final coverId = doc['cover_i'];
    return SearchResult(
      olKey: doc['key'] as String? ?? '',
      gbId: '',
      title: doc['title'] as String? ?? '',
      author: (doc['author_name'] as List<dynamic>?)?.first as String? ?? 'Unknown Author',
      cover: coverId != null
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : '',
      year: (doc['first_publish_year'] as int?)?.toString() ?? '',
      isbn: (doc['isbn'] as List<dynamic>?)?.first as String? ?? '',
      genres: ((doc['subject'] as List<dynamic>?) ?? [])
          .take(6)
          .map((s) => s.toString())
          .toList(),
      description: '',
      pages: doc['number_of_pages_median'] as int? ?? 0,
    );
  }
}
