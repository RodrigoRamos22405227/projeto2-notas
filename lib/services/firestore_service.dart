import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference? get _notesCollection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('notes');
  }

  Stream<List<Note>> getNotesStream() {
    final collection = _notesCollection;
    if (collection == null) {
      return Stream.value([]);
    }

    return collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data() as Map);
        return Note.fromMap(data, doc.id);
      }).toList();
    });
  }

  Future<void> addNote(Note note) async {
    final collection = _notesCollection;
    if (collection == null) throw Exception('Utilizador não autenticado.');
    await collection.add(note.toMap());
  }

  Future<void> updateNote(Note note) async {
    final collection = _notesCollection;
    if (collection == null) throw Exception('Utilizador não autenticado.');
    await collection.doc(note.id).update(note.toMap());
  }

  Future<void> deleteNote(String id) async {
    final collection = _notesCollection;
    if (collection == null) throw Exception('Utilizador não autenticado.');
    await collection.doc(id).delete();
  }
}