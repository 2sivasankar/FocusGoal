//target_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/target/target_model.dart';

class TargetService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<void> addTarget(TargetModel target) async {
    await _db.collection('targets').doc(target.id).set(target.toMap());
  }

  Future<List<TargetModel>> fetchTargets() async {
    final snapshot = await _db.collection('targets').get();

    return snapshot.docs.map((doc) {
      return TargetModel.fromMap(doc.data(), doc.id);
    }).toList();
  }

  Future<void> deleteTarget(String targetId) async {
    await _db.collection('targets').doc(targetId).delete();
  }
}
