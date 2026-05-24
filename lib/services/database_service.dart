import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, 'folio.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE books (
            id          TEXT PRIMARY KEY,
            ol_key      TEXT,
            gb_id       TEXT,
            title       TEXT NOT NULL,
            author      TEXT NOT NULL,
            cover       TEXT,
            year        TEXT,
            isbn        TEXT,
            genres      TEXT,
            description TEXT,
            pages       INTEGER,
            collection  TEXT NOT NULL,
            rating      INTEGER DEFAULT 0,
            notes       TEXT,
            quotes      TEXT,
            start_date  TEXT,
            finish_date TEXT,
            date_added  TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ── CRUD ───────────────────────────────────────────────────────────────────

  Future<void> insertBook(Book book) async {
    final db = await database;
    await db.insert('books', book.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateBook(Book book) async {
    final db = await database;
    await db.update('books', book.toMap(),
        where: 'id = ?', whereArgs: [book.id]);
  }

  Future<void> deleteBook(String id) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Book>> getByCollection(String collection) async {
    final db   = await database;
    final maps = await db.query(
      'books',
      where: 'collection = ?',
      whereArgs: [collection],
      orderBy: 'date_added DESC',
    );
    return maps.map(Book.fromMap).toList();
  }

  Future<List<Book>> getAll() async {
    final db   = await database;
    final maps = await db.query('books', orderBy: 'date_added DESC');
    return maps.map(Book.fromMap).toList();
  }

  Future<bool> existsByTitleAuthor(String title, String author) async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'LOWER(title) = ? AND LOWER(author) = ?',
      whereArgs: [title.toLowerCase(), author.toLowerCase()],
      limit: 1,
    );
    return result.isNotEmpty;
  }
}
