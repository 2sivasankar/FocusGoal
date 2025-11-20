import 'package:firebase_database/firebase_database.dart';
import '../../../data/models/screentime/screen_time_model.dart';

class WebScreenTimeService {
  final _db = FirebaseDatabase.instance.ref();
  String formatDate(DateTime date) {
    return date.toIso8601String().split("T")[0];
  }

  Future<ScreenTimeModel?> getScreenTimeByDate(String dateString) async {
    final snap = await _db.child("web_screentime/$dateString").get();

    if (!snap.exists) return null;

    return ScreenTimeModel.fromMap(snap.value as Map);
  }

  Future<ScreenTimeModel?> getTodayScreenTime() async {
    final today = formatDate(DateTime.now());
    return getScreenTimeByDate(today);
  }

  Future<List<Map<String, dynamic>>> getLast7Days() async {
    List<Map<String, dynamic>> results = [];

    for (int i = 0; i < 7; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateStr = formatDate(date);

      final snap = await _db.child("web_screentime/$dateStr").get();
      if (snap.exists) {
        results.add({
          "date": dateStr,
          "data": ScreenTimeModel.fromMap(snap.value as Map),
        });
      }
    }
    return results;
  }

  Future<List<Map<String, dynamic>>> getLast30Days() async {
    List<Map<String, dynamic>> results = [];

    for (int i = 0; i < 30; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateStr = formatDate(date);

      final snap = await _db.child("web_screentime/$dateStr").get();
      if (snap.exists) {
        results.add({
          "date": dateStr,
          "data": ScreenTimeModel.fromMap(snap.value as Map),
        });
      }
    }

    return results;
  }
}
