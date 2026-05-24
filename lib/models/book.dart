import 'dart:convert';
import 'note.dart';

enum Collection { library, wishlist }

class Book {
  final String id;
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

  // Personal fields
  final Collection collection;
  final int rating;
  final List<Note> notes;
  final List<String> quotes;
  final String? startDate;
  final String? finishDate;
  final DateTime dateAdded;

  const Book({
    required this.id,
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
    required this.collection,
    required this.rating,
    required this.notes,
    required this.quotes,
    this.startDate,
    this.finishDate,
    required this.dateAdded,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'ol_key': olKey,
        'gb_id': gbId,
        'title': title,
        'author': author,
        'cover': cover,
        'year': year,
        'isbn': isbn,
        'genres': jsonEncode(genres),
        'description': description,
        'pages': pages,
        'collection': collection.name,
        'rating': rating,
        'notes': Note.listToJson(notes),
        'quotes': jsonEncode(quotes),
        'start_date': startDate,
        'finish_date': finishDate,
        'date_added': dateAdded.toIso8601String(),
      };

  factory Book.fromMap(Map<String, dynamic> map) => Book(
        id: map['id'] as String,
        olKey: map['ol_key'] as String? ?? '',
        gbId: map['gb_id'] as String? ?? '',
        title: map['title'] as String,
        author: map['author'] as String,
        cover: map['cover'] as String? ?? '',
        year: map['year'] as String? ?? '',
        isbn: map['isbn'] as String? ?? '',
        genres: List<String>.from(
            jsonDecode(map['genres'] as String? ?? '[]') as List),
        description: map['description'] as String? ?? '',
        pages: map['pages'] as int? ?? 0,
        collection: Collection.values.byName(map['collection'] as String),
        rating: map['rating'] as int? ?? 0,
        notes: Note.listFromJson(map['notes'] as String? ?? ''),
        quotes: List<String>.from(
            jsonDecode(map['quotes'] as String? ?? '[]') as List),
        startDate: map['start_date'] as String?,
        finishDate: map['finish_date'] as String?,
        dateAdded: DateTime.parse(map['date_added'] as String),
      );

  Book copyWith({
    String? id,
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
    Collection? collection,
    int? rating,
    List<Note>? notes,
    List<String>? quotes,
    String? startDate,
    String? finishDate,
    DateTime? dateAdded,
  }) =>
      Book(
        id: id ?? this.id,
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
        collection: collection ?? this.collection,
        rating: rating ?? this.rating,
        notes: notes ?? this.notes,
        quotes: quotes ?? this.quotes,
        startDate: startDate ?? this.startDate,
        finishDate: finishDate ?? this.finishDate,
        dateAdded: dateAdded ?? this.dateAdded,
      );
}
