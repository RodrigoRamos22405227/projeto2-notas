import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  final String id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;
  final String? imageBase64;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    DateTime? createdAt,
    this.imageBase64,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
      'imageBase64': imageBase64,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map, String documentId) {
    final rawDate = map['createdAt'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    return Note(
      id: documentId,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      category: map['category'] ?? 'Geral',
      createdAt: parsedDate,
      imageBase64: map['imageBase64'],
    );
  }
}