//project_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/project_model.dart';

import '../../data/models/progress_node_model.dart';

class ProjectService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String _idFromTitle(String title) =>
      title.trim().replaceAll(' ', '_').toLowerCase();

  //creation
  Future<void> createProject(ProjectModel project) async {
    await _db.collection('projects').doc(project.id).set(project.toMap());
  }

  Future<void> addSubject(String projectId, ProgressNode subject) async {
    final id = _idFromTitle(subject.title);
    final ref = _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects');
    try {
      await ref.doc(id).set({
        'title': subject.title,
        'progress': subject.progress,
      });
      // ensure project's subjects progress might be updated elsewhere if desired
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addChapter(
    String projectId,
    String subjectTitle,
    ProgressNode chapter,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapter.title);
    final ref = _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters');
    try {
      await ref.doc(chapterId).set({
        'title': chapter.title,
        'progress': chapter.progress,
      });
      // update subject progress after adding a new chapter (it has 0 progress)
      await _recalculateAndUpdateSubjectProgress(projectId, subjectId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addTopic(
    String projectId,
    String subjectTitle,
    String chapterTitle,
    ProgressNode topic,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    final topicId = _idFromTitle(topic.title);
    final ref = _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics');

    try {
      await ref.doc(topicId).set({
        'title': topic.title,
        'progress': topic.progress,
      });
      // update chapter progress
      await _recalculateAndUpdateChapterProgress(
        projectId,
        subjectId,
        chapterId,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addSubtopic(
    String projectId,
    String subjectTitle,
    String chapterTitle,
    String topicTitle,
    ProgressNode subtopic,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    final topicId = _idFromTitle(topicTitle);
    final subtopicId = _idFromTitle(subtopic.title);

    final ref = _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .doc(topicId)
        .collection('subtopics');

    try {
      await ref.doc(subtopicId).set({
        'title': subtopic.title,
        'progress': subtopic.progress,
      });

      // Immediately recalc topic progress and update parent documents
      await _recalculateAndUpdateTopicProgress(
        projectId,
        subjectId,
        chapterId,
        topicId,
      );
      // Recalc chapter and subject too (they cascade)
      await _recalculateAndUpdateChapterProgress(
        projectId,
        subjectId,
        chapterId,
      );
      await _recalculateAndUpdateSubjectProgress(projectId, subjectId);
    } catch (e) {
      rethrow;
    }
  }

  //read
  Future<List<ProjectModel>> fetchProjects() async {
    final snapshot = await _db.collection('projects').get();

    return snapshot.docs.map((doc) {
      return ProjectModel.fromDoc(doc, []); // subjects fetched later
    }).toList();
  }

  Future<List<ProgressNode>> fetchSubjects(String projectId) async {
    final snapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProgressNode(
        title: data['title'] ?? '',
        progress: (data['progress'] ?? 0.0).toDouble(),
      );
    }).toList();
  }

  Future<List<ProgressNode>> fetchChapters(
    String projectId,
    String subjectTitle,
  ) async {
    final snapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectTitle)
        .collection('chapters')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProgressNode(
        title: data['title'] ?? '',
        progress: (data['progress'] ?? 0.0).toDouble(),
      );
    }).toList();
  }

  Future<List<ProgressNode>> fetchTopics(
    String projectId,
    String subjectTitle,
    String chapterTitle,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    final snapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProgressNode(
        title: data['title'] ?? '',
        progress: (data['progress'] ?? 0.0).toDouble(),
      );
    }).toList();
  }

  Future<List<ProgressNode>> fetchSubtopics(
    String projectId,
    String subjectTitle,
    String chapterTitle,
    String topicTitle,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    final topicId = _idFromTitle(topicTitle);

    final snapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .doc(topicId)
        .collection('subtopics')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProgressNode(
        title: data['title'] ?? '',
        progress: (data['progress'] ?? 0.0).toDouble(),
      );
    }).toList();
  }

  //updation
  Future<void> updateProgress({
    required String projectId,
    required List<String> path,
    required double progress,
  }) async {
    // path is expected as alternating collectionName, docId (already sanitized if needed)
    DocumentReference ref = _db.collection('projects').doc(projectId);
    for (int i = 0; i < path.length; i += 2) {
      final collectionName = path[i];
      final docId = path[i + 1];
      ref = ref.collection(collectionName).doc(docId);
    }
    await ref.update({'progress': progress});
  }

  //deletion
  Future<void> deleteProject(String projectId) async {
    await _db.collection('projects').doc(projectId).delete();
  }

  Future<void> deleteSubject(String projectId, String subjectTitle) async {
    final subjectId = _idFromTitle(subjectTitle);
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .delete();
    // optionally recalc project progress
  }

  Future<void> deleteChapter(
    String projectId,
    String subjectTitle,
    String chapterTitle,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .delete();
    await _recalculateAndUpdateSubjectProgress(projectId, subjectId);
  }

  Future<void> deleteTopic(
    String projectId,
    String subjectTitle,
    String chapterTitle,
    String topicTitle,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    final topicId = _idFromTitle(topicTitle);
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .doc(topicId)
        .delete();

    await _recalculateAndUpdateChapterProgress(projectId, subjectId, chapterId);
    await _recalculateAndUpdateSubjectProgress(projectId, subjectId);
  }

  Future<void> deleteSubtopic(
    String projectId,
    String subjectTitle,
    String chapterTitle,
    String topicTitle,
    String subtopicTitle,
  ) async {
    final subjectId = _idFromTitle(subjectTitle);
    final chapterId = _idFromTitle(chapterTitle);
    final topicId = _idFromTitle(topicTitle);
    final subtopicId = _idFromTitle(subtopicTitle);

    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .doc(topicId)
        .collection('subtopics')
        .doc(subtopicId)
        .delete();

    await _recalculateAndUpdateTopicProgress(
      projectId,
      subjectId,
      chapterId,
      topicId,
    );
    await _recalculateAndUpdateChapterProgress(projectId, subjectId, chapterId);
    await _recalculateAndUpdateSubjectProgress(projectId, subjectId);
  }

  // ----- Helper methods to recalculate parent progress -----
  Future<void> _recalculateAndUpdateTopicProgress(
    String projectId,
    String subjectId,
    String chapterId,
    String topicId,
  ) async {
    final subSnapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .doc(topicId)
        .collection('subtopics')
        .get();

    if (subSnapshot.docs.isEmpty) {
      // if no subtopics then topic progress should be 0.0
      await _db
          .collection('projects')
          .doc(projectId)
          .collection('subjects')
          .doc(subjectId)
          .collection('chapters')
          .doc(chapterId)
          .collection('topics')
          .doc(topicId)
          .update({'progress': 0.0});
      return;
    }

    double total = 0.0;
    for (final d in subSnapshot.docs) {
      final p = (d.data()['progress'] ?? 0.0).toDouble();
      total += p;
    }
    final avg = total / subSnapshot.docs.length;
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .doc(topicId)
        .update({'progress': avg});
  }

  Future<void> _recalculateAndUpdateChapterProgress(
    String projectId,
    String subjectId,
    String chapterId,
  ) async {
    final topicSnapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .collection('topics')
        .get();

    if (topicSnapshot.docs.isEmpty) {
      await _db
          .collection('projects')
          .doc(projectId)
          .collection('subjects')
          .doc(subjectId)
          .collection('chapters')
          .doc(chapterId)
          .update({'progress': 0.0});
      return;
    }

    double total = 0.0;
    for (final d in topicSnapshot.docs) {
      final p = (d.data()['progress'] ?? 0.0).toDouble();
      total += p;
    }
    final avg = total / topicSnapshot.docs.length;
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .doc(chapterId)
        .update({'progress': avg});
  }

  Future<void> _recalculateAndUpdateSubjectProgress(
    String projectId,
    String subjectId,
  ) async {
    final chapterSnapshot = await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .collection('chapters')
        .get();

    if (chapterSnapshot.docs.isEmpty) {
      await _db
          .collection('projects')
          .doc(projectId)
          .collection('subjects')
          .doc(subjectId)
          .update({'progress': 0.0});
      return;
    }

    double total = 0.0;
    for (final d in chapterSnapshot.docs) {
      final p = (d.data()['progress'] ?? 0.0).toDouble();
      total += p;
    }
    final avg = total / chapterSnapshot.docs.length;
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('subjects')
        .doc(subjectId)
        .update({'progress': avg});
  }
}
