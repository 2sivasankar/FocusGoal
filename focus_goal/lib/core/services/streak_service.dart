// lib/core/services/streak_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class StreakService {
  final _db = FirebaseFirestore.instance;
  final String collection = "streaks";

  /// Convert date → yyyy-MM-dd
  String _key(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  String todayKey() => _key(DateTime.now());

  // ---------------------------------------------------------------------------
  // FETCH ALL STREAK DOCUMENTS
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchAllStreaksRaw() async {
    final snap = await _db.collection(collection).get();

    print("📘 SERVICE → Fetching all streaks... count: ${snap.docs.length}");

    return snap.docs.map((e) => {"id": e.id, ...e.data()}).toList();
  }

  // ---------------------------------------------------------------------------
  // CREATE A NEW STREAK
  // ---------------------------------------------------------------------------
  Future<void> createStreak({
    required String title,
    required String description,
  }) async {
    final doc = _db.collection(collection).doc();
    await doc.set({"title": title, "description": description, "days": {}});

    print("✨ SERVICE → Created streak '$title' (ID: ${doc.id})");
  }

  // ---------------------------------------------------------------------------
  // EDIT STREAK
  // ---------------------------------------------------------------------------
  Future<void> editStreak({
    required String id,
    required String title,
    required String description,
  }) async {
    await _db.collection(collection).doc(id).update({
      "title": title,
      "description": description,
    });

    print("📝 SERVICE → Edited streak $id");
  }

  // ---------------------------------------------------------------------------
  // DELETE STREAK
  // ---------------------------------------------------------------------------
  Future<void> deleteStreak(String id) async {
    await _db.collection(collection).doc(id).delete();

    print("❌ SERVICE → Deleted streak $id");
  }

  // ---------------------------------------------------------------------------
  // MERGE DAY FIX — WORKS WITH OLD FIRESTORE STRUCTURE
  // ---------------------------------------------------------------------------
  Future<void> _mergeDay(String streakId, String key, int rating) async {
    print("🔧 SERVICE → Merging $key = $rating into streak $streakId");

    final doc = await _db.collection(collection).doc(streakId).get();
    final existing = Map<String, dynamic>.from(doc.data() ?? {});

    // Extract existing "days" map OR fallback:
    Map<String, dynamic> days = {};

    // Pick only keys starting with "days."
    existing.forEach((fieldKey, fieldValue) {
      if (fieldKey.startsWith("days.")) {
        days[fieldKey] = fieldValue;
      }
    });

    // Update the new entry
    days["days.$key"] = {
      "rating": rating,
      "updatedAt": FieldValue.serverTimestamp(),
    };

    // Save back
    await _db
        .collection(collection)
        .doc(streakId)
        .set(days, SetOptions(merge: true));

    print("✅ SERVICE → Updated Firestore days: $days");
  }

  // ---------------------------------------------------------------------------
  // UPDATE RATING FOR TODAY
  // ---------------------------------------------------------------------------
  Future<void> updateDayRating({
    required String streakId,
    required int rating,
  }) async {
    await _mergeDay(streakId, todayKey(), rating);
  }

  // ---------------------------------------------------------------------------
  // UPDATE RATING FOR SPECIFIC DATE
  // ---------------------------------------------------------------------------
  Future<void> updateSpecificDayRating({
    required String streakId,
    required DateTime date,
    required int rating,
  }) async {
    await _mergeDay(streakId, _key(date), rating);
  }

  // ---------------------------------------------------------------------------
  // LOAD DATASET (FIXED VERSION)
  // ---------------------------------------------------------------------------
  Future<Map<DateTime, int>> loadDataset(String streakId) async {
    final doc = await _db.collection(collection).doc(streakId).get();
    final data = doc.data();

    print("🔥 Raw Firestore doc for $streakId: $data");

    if (!doc.exists || data == null) return {};

    final map = <DateTime, int>{};

    // FIX: Detect fields like "days.2025-11-14"
    data.forEach((fieldKey, value) {
      if (fieldKey.startsWith("days.")) {
        final dateKey = fieldKey.replaceFirst("days.", "");

        try {
          final parts = dateKey.split("-");
          final date = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );

          final rating = value["rating"] ?? 0;

          map[date] = rating;

          print("🌈 SERVICE → Parsed $dateKey → $rating");
        } catch (e) {
          print("❌ ERROR parsing date field '$fieldKey': $e");
        }
      }
    });

    print("🔥 SERVICE → Final dataset map: $map");

    return map;
  }

  // ---------------------------------------------------------------------------
  // CURRENT STREAK
  // ---------------------------------------------------------------------------
  Future<int> getCurrentStreak(String streakId) async {
    final doc = await _db.collection(collection).doc(streakId).get();
    final data = doc.data() ?? {};

    print("📗 SERVICE → Calculating CURRENT streak for $streakId...");

    // Extract all days
    final days = <String, dynamic>{};
    data.forEach((key, value) {
      if (key.startsWith("days.")) {
        days[key.replaceFirst("days.", "")] = value;
      }
    });

    print("📗 DAYS MAP → $days");

    int count = 0;
    DateTime today = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final d = today.subtract(Duration(days: i));
      final key = _key(d);

      if (!days.containsKey(key)) break;

      final rating = days[key]["rating"];
      if (rating == null || rating == 0) break;

      count++;
    }

    print("🔥 CURRENT STREAK → $count days");

    return count;
  }

  // ---------------------------------------------------------------------------
  // LONGEST STREAK
  // ---------------------------------------------------------------------------
  Future<int> getLongestStreak(String streakId) async {
    final doc = await _db.collection(collection).doc(streakId).get();
    final data = doc.data() ?? {};

    print("📙 SERVICE → Calculating LONGEST streak for $streakId...");

    // Extract keys
    final raw = <String, dynamic>{};
    data.forEach((key, value) {
      if (key.startsWith("days.")) {
        raw[key.replaceFirst("days.", "")] = value;
      }
    });

    final keys = raw.keys.toList()..sort();

    print("🔤 SORTED KEYS → $keys");

    int longest = 0;
    int current = 0;
    DateTime? prev;

    for (final k in keys) {
      final parts = k.split("-");
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );

      final rating = raw[k]["rating"] ?? 0;

      if (rating == 0) {
        current = 0;
        continue;
      }

      if (prev == null || date.difference(prev).inDays == 1) {
        current++;
      } else {
        current = 1;
      }

      if (current > longest) longest = current;
      prev = date;
    }

    print("🏆 LONGEST STREAK → $longest days");

    return longest;
  }
}
