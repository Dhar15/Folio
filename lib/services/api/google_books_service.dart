import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/search_result.dart';

class GoogleBooksService {
  static const _base = 'https://www.googleapis.com/books/v1/volumes';

  Future<List<SearchResult>> search(String query) async {
    final uri = Uri.parse('$_base?q=${Uri.encodeComponent(query)}&maxResults=12');
    final res  = await http.get(uri);
    if (res.statusCode != 200) return [];

    final data  = jsonDecode(res.body) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? [];
    return items
        .map((item) => _normalize(item as Map<String, dynamic>))
        .where((r) => r.title.isNotEmpty)
        .toList();
  }

  SearchResult _normalize(Map<String, dynamic> item) {
    final v       = item['volumeInfo'] as Map<String, dynamic>? ?? {};
    final images  = v['imageLinks'] as Map<String, dynamic>?;
    final ids     = (v['industryIdentifiers'] as List<dynamic>?) ?? [];

    final isbn = ids
        .cast<Map<String, dynamic>>()
        .firstWhere(
          (i) => i['type'] == 'ISBN_13',
          orElse: () => ids.isNotEmpty
              ? ids.first as Map<String, dynamic>
              : <String, dynamic>{},
        )['identifier'] as String? ?? '';

    final rawCover = (images?['thumbnail'] ?? images?['smallThumbnail'] ?? '') as String;

    return SearchResult(
      olKey: '',
      gbId: item['id'] as String? ?? '',
      title: v['title'] as String? ?? '',
      author: (v['authors'] as List<dynamic>?)?.first as String? ?? 'Unknown Author',
      cover: rawCover.replaceFirst('http://', 'https://'),
      year: ((v['publishedDate'] as String?) ?? '').split('-').first,
      isbn: isbn,
      genres: ((v['categories'] as List<dynamic>?) ?? [])
          .map((c) => c.toString())
          .toList(),
      description: v['description'] as String? ?? '',
      pages: v['pageCount'] as int? ?? 0,
    );
  }
}
