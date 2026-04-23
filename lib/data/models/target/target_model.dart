//targer_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class TargetModel {
  final String id;
  final String title;
  final DateTime endDate;

  TargetModel({required this.id, required this.title, required this.endDate});

  int daysLeft() {
    final now = DateTime.now();
    return endDate.difference(now).inDays;
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'endDate': Timestamp.fromDate(endDate),
  };
  factory TargetModel.fromMap(Map<String, dynamic> map, String id) {
    return TargetModel(
      id: id,
      title: map['title'],
      endDate: (map['endDate'] as Timestamp).toDate(),
    );
  }
}
