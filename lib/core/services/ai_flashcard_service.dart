import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../../secrets.dart';
import '../../../data/models/flashcard/flash_card_model.dart';

class AiFlashcardService {
  final _collection = FirebaseFirestore.instance.collection('flashcards');
  final String _apiKey = Secrets.grokApiKey;

  final String _endpoint =
      "https://api.groq.com/openai/v1/chat/completions"; // Groq endpoint

  AiFlashcardService() {
    print("🚀 Initializing Groq Flashcard Service...");
    print("🔑 Groq API Key Exists? ${_apiKey.isNotEmpty}");
  }

  Future<List<Map<String, String>>> generateFlashcards(String topic) async {
    print("📌 generateFlashcards() called with topic: $topic");

    final prompt =
        """
Generate many flashcards for the topic: $topic

Use EXACT format:
Front: <question or prompt>
Back: <answer>

Do NOT add explanations, numbers, bullet points, extra text.
""";

    final body = {
      "model": "llama-3.1-8b-instant",
      "messages": [
        {"role": "user", "content": prompt},
      ],
      "max_tokens": 800,
      "temperature": 0.2,
    };

    print("📝 Sending request to Groq...");
    print(jsonEncode(body));

    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $_apiKey",
        },
        body: jsonEncode(body),
      );

      print("🌐 Groq Status Code: ${response.statusCode}");

      if (response.statusCode != 200) {
        print("❌ Groq Error Body: ${response.body}");
        return [];
      }

      final data = jsonDecode(response.body);
      final text = data["choices"][0]["message"]["content"] ?? "";

      print("\n🔍 RAW GROQ RESPONSE:");
      print("--------------------------------");
      print(text);
      print("--------------------------------\n");

      return _parseFlashcards(text);
    } catch (e, st) {
      print("❌ Exception calling Groq: $e");
      print(st);
      return [];
    }
  }

  //-------------------------------------------------------
  //  PARSE FLASHCARDS FROM RAW TEXT
  //-------------------------------------------------------
  List<Map<String, String>> _parseFlashcards(String text) {
    final regex = RegExp(
      r"Front\s*:\s*(.*?)\s*Back\s*:\s*(.*?)(?=Front\s*:|$)",
      dotAll: true,
      caseSensitive: false,
    );

    final matches = regex.allMatches(text);
    final cards = <Map<String, String>>[];

    for (final m in matches) {
      final front = m.group(1)!.trim();
      final back = m.group(2)!.trim();

      if (front.isNotEmpty && back.isNotEmpty) {
        cards.add({"front": front, "back": back});
      }
    }

    print("✅ Parsed ${cards.length} flashcards.");
    return cards;
  }

  //-------------------------------------------------------
  //  SAVE FLASHCARDS TO FIRESTORE
  //-------------------------------------------------------
  Future<void> addFlashcardsBatch(List<Map<String, String>> cards) async {
    print("💾 Saving ${cards.length} AI flashcards...");

    final batch = FirebaseFirestore.instance.batch();

    for (var card in cards) {
      final doc = _collection.doc();
      batch.set(doc, {
        "front": card["front"],
        "back": card["back"],
        "createdAt": DateTime.now(),
      });
    }

    await batch.commit();

    print("✅ Flashcards saved!");
  }

  //-------------------------------------------------------
  //  STREAM AI FLASHCARDS (for a page like FlashcardPage)
  //-------------------------------------------------------
  Stream<List<FlashcardModel>> getFlashcards() {
    return _collection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => FlashcardModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  //-------------------------------------------------------
  //  ADD / UPDATE / DELETE
  //-------------------------------------------------------
  Future<void> addFlashcard(String front, String back) async {
    await _collection.add({
      "front": front,
      "back": back,
      "createdAt": DateTime.now(),
    });
  }

  Future<void> updateFlashcard(String id, String front, String back) async {
    await _collection.doc(id).update({"front": front, "back": back});
  }

  Future<void> deleteFlashcard(String id) async {
    await _collection.doc(id).delete();
  }
}
