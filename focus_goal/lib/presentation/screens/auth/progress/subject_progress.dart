// subject_progress.dart

import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/project_service.dart';
import '../../../widgets/add_item_dialog.dart';
import '../../../../data/models/progress_node_model.dart';
import 'chapter_progress.dart';

class SubjectProgress extends StatefulWidget {
  final String projectId;
  final String subjectTitle;

  const SubjectProgress({
    super.key,
    required this.projectId,
    required this.subjectTitle,
  });

  @override
  State<SubjectProgress> createState() => _SubjectProgressState();
}

class _SubjectProgressState extends State<SubjectProgress> {
  final ProjectService _service = ProjectService();
  bool expanded = false;
  bool isLoading = false;
  List<ProgressNode> chapters = [];

  String get subjectId =>
      widget.subjectTitle.trim().replaceAll(' ', '_').toLowerCase();

  // ---------------------- LOAD CHAPTERS -----------------------
  Future<void> _loadChapters() async {
    try {
      setState(() => isLoading = true);

      final fetched = await _service.fetchChapters(
        widget.projectId,
        widget.subjectTitle,
      );

      if (!mounted) return;
      setState(() {
        chapters = fetched;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading chapters: $e")));
    }
  }

  // ---------------------- ADD CHAPTER --------------------------
  Future<void> _createChapter() async {
    await showAddItemDialog(
      context: context,
      title: "Add New Chapter",
      fields: ["Chapter Title"],
      onSubmit: (data) async {
        final title = data["Chapter Title"]!.trim();
        if (title.isEmpty) return;

        final chapter = ProgressNode(title: title, progress: 0.0);

        try {
          await _service.addChapter(
            widget.projectId,
            widget.subjectTitle,
            chapter,
          );
          await _loadChapters(); // refresh list
          await _updateSubjectProgress(); // update Firestore
        } catch (e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error adding: $e")));
        }
      },
    );
  }

  // ------------------- DELETE SUBJECT ------------------------
  Future<void> _deleteSubject() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Subject"),
        content: Text(
          "Are you sure you want to delete '${widget.subjectTitle}'?",
        ),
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
      await _service.deleteSubject(widget.projectId, widget.subjectTitle);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Subject deleted successfully")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting: $e")));
    }
  }

  // ---------------------- EXPAND / COLLAPSE ----------------------------
  void _toggleExpand() async {
    setState(() => expanded = !expanded);

    if (expanded && chapters.isEmpty) {
      await _loadChapters();
    }
  }

  // ---------------------- SUBJECT PROGRESS ------------------------------
  double get subjectProgress {
    if (chapters.isEmpty) return 0;
    double total = 0.0;
    for (final c in chapters) {
      total += c.progress;
    }
    return total / chapters.length;
  }

  Future<void> _updateSubjectProgress() async {
    final progressValue = subjectProgress;

    try {
      await _service.updateProgress(
        projectId: widget.projectId,
        path: ["subjects", subjectId],
        progress: progressValue,
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;

    final progress = subjectProgress;
    final completed = progress == 1.0;

    return Card(
      margin: const EdgeInsets.all(16),
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- HEADER -----------------
            GestureDetector(
              onTap: _toggleExpand,
              child: Row(
                children: [
                  // PROGRESS CIRCLE
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 6,
                          backgroundColor: colors.surfaceContainerHighest,
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        "${(progress * 100).toStringAsFixed(0)}%",
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 16),

                  // SUBJECT TITLE
                  Expanded(
                    child: Text(
                      widget.subjectTitle,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                  ),

                  // DELETE ICON
                  GestureDetector(
                    onTap: _deleteSubject,
                    child: Icon(
                      Icons.delete_outline,
                      color: colors.error.withOpacity(0.9),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // EXPAND ARROW
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.onSurfaceVariant,
                  ),

                  const SizedBox(width: 8),

                  // COMPLETED CHECKMARK
                  Icon(
                    completed ? Icons.check_circle : Icons.check_circle_outline,
                    color: completed ? colors.tertiary : colors.outlineVariant,
                  ),
                ],
              ),
            ),

            // ---------------- EXPANDED BODY -----------------
            if (expanded)
              isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 12),

                        // LIST OF CHAPTERS
                        ...chapters.map(
                          (chapter) => ChapterProgress(
                            node: chapter,
                            onChanged: () async {
                              await _loadChapters();
                              await _updateSubjectProgress();
                            },
                            level: 1,
                            projectId: widget.projectId,
                            subjectTitle: widget.subjectTitle,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ADD CHAPTER BUTTON
                        Center(
                          child: TextButton.icon(
                            onPressed: _createChapter,
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text("Add Chapter"),
                          ),
                        ),
                      ],
                    ),
          ],
        ),
      ),
    );
  }
}
