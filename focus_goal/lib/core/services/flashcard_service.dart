import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/flashcard/flash_card_model.dart';

class FlashcardService {
  final _collection = FirebaseFirestore.instance.collection('flashcards');

  /// Stream all flashcards in real-time
  Stream<List<FlashcardModel>> getFlashcards() {
    return _collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data(); // Map<String, dynamic>
        return FlashcardModel.fromMap(doc.id, data);
      }).toList();
    });
  }

  /// Add a new flashcard
  Future<void> addFlashcard(String front, String back) async {
    await _collection.add({'front': front, 'back': back});
  }

  /// Update an existing card
  Future<void> updateFlashcard(String id, String front, String back) async {
    await _collection.doc(id).update({'front': front, 'back': back});
  }

  /// Delete a flashcard
  Future<void> deleteFlashcard(String id) async {
    await _collection.doc(id).delete();
  }
}
