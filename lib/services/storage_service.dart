import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';
import '../constants/storage_keys.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Library ──────────────────────────────────────────────────────────────

  Future<List<Book>> loadLibrary() => _loadBooks(StorageKeys.library);

  Future<void> saveLibrary(List<Book> books) =>
      _saveBooks(StorageKeys.library, books);

  // ── Wishlist ─────────────────────────────────────────────────────────────

  Future<List<Book>> loadWishlist() => _loadBooks(StorageKeys.wishlist);

  Future<void> saveWishlist(List<Book> books) =>
      _saveBooks(StorageKeys.wishlist, books);

  // ── Internals ─────────────────────────────────────────────────────────────

  Future<List<Book>> _loadBooks(String key) async {
    try {
      final raw = _prefs?.getString(key);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Book.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveBooks(String key, List<Book> books) async {
    try {
      final encoded = jsonEncode(books.map((b) => b.toJson()).toList());
      await _prefs?.setString(key, encoded);
    } catch (e) {
      debugPrint('[StorageService] Failed to save $key: $e');
    }
  }
}
