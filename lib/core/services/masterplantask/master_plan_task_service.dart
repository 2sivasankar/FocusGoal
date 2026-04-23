//focus_goal/lib/core/services/masterplantask/master_plan_task_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:focus_goal/data/models/masterplantask/master_plan_task_model.dart';

class MasterPlanTaskService {
  final CollectionReference tasksRef = FirebaseFirestore.instance.collection(
    "master_planner",
  );

  Future<void> addTask(MasterPlanTask task) async {
    final id = tasksRef.doc().id;
    await tasksRef.doc(id).set(task.copyWith(id: id).toMap());
  }

  Future<void> deleteTask(String id) async {
    await tasksRef.doc(id).delete();
  }

  Stream<List<MasterPlanTask>> fetchTasks() {
    return tasksRef.orderBy("date", descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return MasterPlanTask.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  Future<MasterPlanTask?> getTask(String taskId) async {
    final doc = await tasksRef.doc(taskId).get();
    if (!doc.exists) return null;
    return MasterPlanTask.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<void> updateTask(String taskId, MasterPlanTask updated) async {
    await tasksRef.doc(taskId).set({
      "taskName": updated.taskName,
      "date": updated.date.toIso8601String(),
      "learningTime": updated.learningTime,
      "executionTime": updated.executionTime,
      "bufferTime": updated.bufferTime,
      "learningFactor": updated.learningFactor,
      "actualTime": updated.actualTime,
      "reviewSummary": updated.reviewSummary,
    }, SetOptions(merge: true));
  }
}
