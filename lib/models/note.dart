import 'dart:convert';

class Note {
  final String id;
  final String text;
  final DateTime timestamp;

  const Note({
    required this.id,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        text: json['text'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  static List<Note> listFromJson(String jsonStr) {
    if (jsonStr.isEmpty) return [];
    final List<dynamic> list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => Note.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String listToJson(List<Note> notes) =>
      jsonEncode(notes.map((n) => n.toJson()).toList());

  Note copyWith({String? id, String? text, DateTime? timestamp}) => Note(
        id: id ?? this.id,
        text: text ?? this.text,
        timestamp: timestamp ?? this.timestamp,
      );
}
