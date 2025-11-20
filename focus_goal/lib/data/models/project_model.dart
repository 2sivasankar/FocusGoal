//project_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'progress_node_model.dart';

class ProjectModel {
  final String id;
  final String title;
  final double progress;
  final List<ProgressNode> subjects;

  ProjectModel({
    required this.id,
    required this.title,
    required this.progress,
    required this.subjects,
  });
  Map<String, dynamic> toMap() {
    return {'title': title, 'progress': progress};
  }

  factory ProjectModel.fromDoc(
    DocumentSnapshot doc,
    List<ProgressNode> subjects,
  ) {
    final data = doc.data() as Map<String, dynamic>;
    return ProjectModel(
      id: doc.id,
      title: data['title'] ?? '',
      progress: (data['progress'] ?? 0.0).toDouble(),
      subjects: subjects,
    );
  }
}
