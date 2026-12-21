import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/firestore_service.dart';

class NoteProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Stream<List<Note>> get notesStream => _firestoreService.getNotesStream();

  Future<void> addNote(
      String title,
      String content,
      String category, {
        String? imageBase64,
      }) async {
    final newNote = Note(
      id: '',
      title: title,
      content: content,
      category: category,
      imageBase64: imageBase64,
    );
    await _firestoreService.addNote(newNote);
  }

  Future<void> updateNote(
      Note existingNote,
      String title,
      String content,
      String category, {
        String? imageBase64,
      }) async {
    final updatedNote = Note(
      id: existingNote.id,
      title: title,
      content: content,
      category: category,
      createdAt: existingNote.createdAt,
      imageBase64: imageBase64 ?? existingNote.imageBase64,
    );
    await _firestoreService.updateNote(updatedNote);
  }

  Future<void> deleteNote(String id) async {
    await _firestoreService.deleteNote(id);
  }
}