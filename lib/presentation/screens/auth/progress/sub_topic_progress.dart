// sub_topic_progress.dart

import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/project_service.dart';
import '../../../../data/models/progress_node_model.dart';
import '../../../widgets/add_item_dialog.dart';

class SubTopicProgress extends StatefulWidget {
  final String projectId;
  final String subjectTitle;
  final String chapterTitle;
  final String topicTitle;

  const SubTopicProgress({
    super.key,
    required this.projectId,
    required this.subjectTitle,
    required this.chapterTitle,
    required this.topicTitle,
  });

  @override
  State<SubTopicProgress> createState() => _SubTopicProgressState();
}

class _SubTopicProgressState extends State<SubTopicProgress> {
  final ProjectService _service = ProjectService();

  bool expanded = false;
  bool isLoading = false;
  List<ProgressNode> subtopics = [];

  String get subjectId =>
      widget.subjectTitle.trim().replaceAll(' ', '_').toLowerCase();

  String get chapterId =>
      widget.chapterTitle.trim().replaceAll(' ', '_').toLowerCase();

  String get topicId =>
      widget.topicTitle.trim().replaceAll(' ', '_').toLowerCase();

  // ---------------------- LOAD SUBTOPICS ----------------------
  Future<void> _loadSubtopics() async {
    setState(() => isLoading = true);

    try {
      final fetched = await _service.fetchSubtopics(
        widget.projectId,
        widget.subjectTitle,
        widget.chapterTitle,
        widget.topicTitle,
      );

      if (!mounted) return;

      setState(() {
        subtopics = fetched;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading: $e")));
    }
  }

  // ---------------------- ADD SUBTOPIC ----------------------
  Future<void> _createSubtopic() async {
    await showAddItemDialog(
      context: context,
      title: "Add Subtopic",
      fields: ["Subtopic Title"],
      onSubmit: (data) async {
        final title = data["Subtopic Title"]!.trim();
        if (title.isEmpty) return;

        final newSub = ProgressNode(title: title, progress: 0.0);

        try {
          await _service.addSubtopic(
            widget.projectId,
            widget.subjectTitle,
            widget.chapterTitle,
            widget.topicTitle,
            newSub,
          );

          await _loadSubtopics();
          await _updateTopicProgress();
        } catch (e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error adding: $e")));
        }
      },
    );
  }

  // ---------------------- DELETE SUBTOPIC ----------------------
  Future<void> _deleteSubtopic(String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Subtopic"),
        content: Text("Do you want to delete '$title'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _service.deleteSubtopic(
        widget.projectId,
        widget.subjectTitle,
        widget.chapterTitle,
        widget.topicTitle,
        title,
      );

      await _loadSubtopics();
      await _updateTopicProgress();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Subtopic deleted")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting: $e")));
    }
  }

  // ---------------------- EXPAND ----------------------
  void _toggleExpand() async {
    setState(() => expanded = !expanded);

    if (expanded && subtopics.isEmpty) {
      await _loadSubtopics();
    }
  }

  // ---------------------- TOPIC PROGRESS ----------------------
  double get topicProgress {
    if (subtopics.isEmpty) return 0.0;

    double total = subtopics.fold(0.0, (sum, s) => sum + s.progress);
    return total / subtopics.length;
  }

  Future<void> _updateTopicProgress() async {
    final value = topicProgress;

    try {
      await _service.updateProgress(
        projectId: widget.projectId,
        path: ["subjects", subjectId, "chapters", chapterId, "topics", topicId],
        progress: value,
      );

      if (mounted) setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating topic: $e")));
    }
  }

  // ---------------------- TOGGLE SUBTOPIC COMPLETION ----------------------
  Future<void> _toggleSubtopic(ProgressNode node) async {
    final updated = node.progress == 1.0 ? 0.0 : 1.0;

    // update subtopic value in firestore
    try {
      await _service.updateProgress(
        projectId: widget.projectId,
        path: [
          "subjects",
          subjectId,
          "chapters",
          chapterId,
          "topics",
          topicId,
          "subtopics",
          node.title.trim().replaceAll(' ', '_').toLowerCase(),
        ],
        progress: updated,
      );

      await _loadSubtopics();
      await _updateTopicProgress();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating: $e")));
    }
  }

  // ---------------------- UI ----------------------
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ---------------- HEADER ----------------
            GestureDetector(
              onTap: _toggleExpand,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.topicTitle,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                  ),

                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),

            // ---------------- EXPANDED AREA ----------------
            if (expanded)
              isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 8),

                        // SUBTOPIC LIST
                        ...subtopics.map((sub) {
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            leading: Checkbox(
                              value: sub.progress == 1.0,
                              onChanged: (_) => _toggleSubtopic(sub),
                            ),
                            title: Text(
                              sub.title,
                              style: text.bodyLarge?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: colors.error,
                              ),
                              onPressed: () => _deleteSubtopic(sub.title),
                            ),
                          );
                        }),

                        const SizedBox(height: 10),

                        // ADD SUBTOPIC BUTTON
                        TextButton.icon(
                          onPressed: _createSubtopic,
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text("Add Subtopic"),
                        ),

                        const SizedBox(height: 8),
                      ],
                    ),
          ],
        ),
      ),
    );
  }
}
