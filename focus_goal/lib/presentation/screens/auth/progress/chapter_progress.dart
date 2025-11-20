// chapter_progress.dart

import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/project_service.dart';
import '../../../../data/models/progress_node_model.dart';
import '../../../widgets/add_item_dialog.dart';
import 'topic_progress.dart';

class ChapterProgress extends StatefulWidget {
  final ProgressNode node;
  final VoidCallback onChanged;

  final int level;

  final String projectId;
  final String subjectTitle;

  const ChapterProgress({
    super.key,
    required this.node,
    required this.onChanged,
    required this.level,
    required this.projectId,
    required this.subjectTitle,
  });

  @override
  State<ChapterProgress> createState() => _ChapterProgressState();
}

class _ChapterProgressState extends State<ChapterProgress> {
  final ProjectService _service = ProjectService();

  bool expanded = false;
  bool isLoading = false;
  List<ProgressNode> topics = [];

  String get chapterId =>
      widget.node.title.trim().replaceAll(' ', '_').toLowerCase();

  // ----------------------- LOAD TOPICS -----------------------
  Future<void> _loadTopics() async {
    try {
      setState(() => isLoading = true);

      final fetched = await _service.fetchTopics(
        widget.projectId,
        widget.subjectTitle,
        widget.node.title,
      );

      if (!mounted) return;
      setState(() {
        topics = fetched;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading topics: $e")));
    }
  }

  // ----------------------- ADD TOPIC ------------------------
  Future<void> _createTopic() async {
    await showAddItemDialog(
      context: context,
      title: "Add Topic",
      fields: ["Topic Title"],
      onSubmit: (data) async {
        final title = data["Topic Title"]!.trim();
        if (title.isEmpty) return;

        final topic = ProgressNode(title: title, progress: 0.0);

        try {
          await _service.addTopic(
            widget.projectId,
            widget.subjectTitle,
            widget.node.title,
            topic,
          );

          await _loadTopics();
          await _updateChapterProgress();
          widget.onChanged(); // update subject
        } catch (e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error adding: $e")));
        }
      },
    );
  }

  // ----------------------- DELETE CHAPTER ------------------------
  Future<void> _deleteChapter() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Chapter"),
        content: Text(
          "Are you sure you want to delete '${widget.node.title}'?",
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
      await _service.deleteChapter(
        widget.projectId,
        widget.subjectTitle,
        widget.node.title,
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Chapter deleted")));
      }

      widget.onChanged(); // update subject
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting: $e")));
    }
  }

  // ----------------------- EXPAND ------------------------
  void _toggleExpand() async {
    setState(() => expanded = !expanded);

    if (expanded && topics.isEmpty) {
      await _loadTopics();
    }
  }

  // ----------------------- CHAPTER PROGRESS ------------------------
  double get chapterProgress {
    if (topics.isEmpty) return 0.0;
    double total = 0.0;
    for (final t in topics) {
      total += t.progress;
    }
    return total / topics.length;
  }

  Future<void> _updateChapterProgress() async {
    final value = chapterProgress;

    try {
      await _service.updateProgress(
        projectId: widget.projectId,
        path: [
          "subjects",
          widget.subjectTitle.trim().replaceAll(' ', '_').toLowerCase(),
          "chapters",
          chapterId,
        ],
        progress: value,
      );

      if (mounted) setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating: $e")));
    }
  }

  // ----------------------- UI ------------------------
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;

    final progress = chapterProgress;
    final completed = progress == 1.0;

    final double leftIndent = 16.0 * widget.level;

    return Padding(
      padding: EdgeInsets.only(left: leftIndent),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: colors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ---------------- HEADER ROW ----------------
              GestureDetector(
                onTap: _toggleExpand,
                child: Row(
                  children: [
                    // Progress Circle
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 55,
                          height: 55,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 6,
                            backgroundColor: colors.surfaceContainerHighest,
                            color: colors.secondary,
                          ),
                        ),
                        Text(
                          "${(progress * 100).toStringAsFixed(0)}%",
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Text(
                        widget.node.title,
                        style: text.titleMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: _deleteChapter,
                      child: Icon(
                        Icons.delete_outline,
                        color: colors.error.withOpacity(0.9),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 8),

                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: colors.onSurfaceVariant,
                    ),

                    const SizedBox(width: 8),

                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      color: completed
                          ? colors.tertiary
                          : colors.outlineVariant,
                    ),
                  ],
                ),
              ),

              // ---------------- EXPANDED BODY ----------------
              if (expanded)
                isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Column(
                        children: [
                          const SizedBox(height: 10),

                          // ---- TOPIC LIST ----
                          ...topics.map(
                            (topic) => TopicProgress(
                              projectId: widget.projectId,
                              subjectTitle: widget.subjectTitle,
                              chapterTitle: widget.node.title,
                              topicNode: topic,
                              level: widget.level + 1,
                              onChanged: () async {
                                await _loadTopics();
                                await _updateChapterProgress();
                                widget.onChanged(); // update subject
                              },
                            ),
                          ),

                          const SizedBox(height: 12),

                          TextButton.icon(
                            onPressed: _createTopic,
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text("Add Topic"),
                          ),
                        ],
                      ),
            ],
          ),
        ),
      ),
    );
  }
}
