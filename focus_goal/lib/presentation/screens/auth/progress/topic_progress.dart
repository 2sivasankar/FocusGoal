// topic_progress.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

import 'package:focus_goal/secrets.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/project_service.dart';
import '../../../../data/models/progress_node_model.dart';
import '../../../widgets/add_item_dialog.dart';

class TopicProgress extends StatefulWidget {
  final String projectId;
  final String subjectTitle;
  final String chapterTitle;

  final ProgressNode topicNode;
  final VoidCallback onChanged;
  final int level;

  const TopicProgress({
    super.key,
    required this.projectId,
    required this.subjectTitle,
    required this.chapterTitle,
    required this.topicNode,
    required this.onChanged,
    required this.level,
  });

  @override
  State<TopicProgress> createState() => _TopicProgressState();
}

class _TopicProgressState extends State<TopicProgress> {
  final ProjectService _service = ProjectService();

  bool expanded = false;
  bool isLoading = false;
  bool aiLoading = false;

  List<ProgressNode> subtopics = [];

  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: Secrets.geminiApiKey,
  );

  //------------------------------------------------------------------
  // DELETE TOPIC
  //------------------------------------------------------------------
  Future<void> _deleteTopic() async {
    await _service.deleteTopic(
      widget.projectId,
      widget.subjectTitle,
      widget.chapterTitle,
      widget.topicNode.title,
    );

    widget.onChanged();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Topic deleted")));
    }
  }

  //------------------------------------------------------------------
  // DELETE SUBTOPIC
  //------------------------------------------------------------------
  Future<void> _deleteSubtopic(String subtopicTitle) async {
    await _service.deleteSubtopic(
      widget.projectId,
      widget.subjectTitle,
      widget.chapterTitle,
      widget.topicNode.title,
      subtopicTitle,
    );

    await _loadSubtopics();
    await _updateTopicProgress();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Subtopic deleted")));
    }
  }

  //------------------------------------------------------------------
  // HELPERS FOR PATHS
  //------------------------------------------------------------------
  String get subjectId =>
      widget.subjectTitle.trim().replaceAll(' ', '_').toLowerCase();
  String get chapterId =>
      widget.chapterTitle.trim().replaceAll(' ', '_').toLowerCase();
  String get topicId =>
      widget.topicNode.title.trim().replaceAll(' ', '_').toLowerCase();

  //------------------------------------------------------------------
  // LOAD SUBTOPICS
  //------------------------------------------------------------------
  Future<void> _loadSubtopics() async {
    setState(() => isLoading = true);

    try {
      final fetched = await _service.fetchSubtopics(
        widget.projectId,
        widget.subjectTitle,
        widget.chapterTitle,
        widget.topicNode.title,
      );

      if (!mounted) return;

      setState(() {
        subtopics = fetched;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  //------------------------------------------------------------------
  // EXPAND TOPIC
  //------------------------------------------------------------------
  void _toggleExpand() async {
    setState(() => expanded = !expanded);
    if (expanded && subtopics.isEmpty) await _loadSubtopics();
  }

  //------------------------------------------------------------------
  // CALCULATE TOPIC PROGRESS
  //------------------------------------------------------------------
  double get topicProgress {
    if (subtopics.isEmpty) return 0.0;
    double total = subtopics.fold(0.0, (s1, s2) => s1 + s2.progress);
    return total / subtopics.length;
  }

  Future<void> _updateTopicProgress() async {
    try {
      await _service.updateProgress(
        projectId: widget.projectId,
        path: ["subjects", subjectId, "chapters", chapterId, "topics", topicId],
        progress: topicProgress,
      );

      widget.onChanged();
      if (mounted) setState(() {});
    } catch (e) {}
  }

  //------------------------------------------------------------------
  // ADD SUBTOPIC
  //------------------------------------------------------------------
  Future<void> _createSubtopic() async {
    await showAddItemDialog(
      context: context,
      title: "Add Subtopic",
      fields: ["Subtopic Title"],
      onSubmit: (data) async {
        final title = data["Subtopic Title"]!.trim();
        if (title.isEmpty) return;

        ProgressNode sub = ProgressNode(title: title, progress: 0.0);

        await _service.addSubtopic(
          widget.projectId,
          widget.subjectTitle,
          widget.chapterTitle,
          widget.topicNode.title,
          sub,
        );

        await _loadSubtopics();
        await _updateTopicProgress();
      },
    );
  }

  //------------------------------------------------------------------
  // SUBTOPIC CHECKBOX TOGGLE
  //------------------------------------------------------------------
  Future<void> _toggleSubtopic(ProgressNode node) async {
    double updatedValue = node.progress == 1.0 ? 0.0 : 1.0;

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
      progress: updatedValue,
    );

    await _loadSubtopics();
    await _updateTopicProgress();
  }

  //------------------------------------------------------------------
  // JSON EXTRACTOR
  //------------------------------------------------------------------
  String _extractJson(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    return raw.substring(start, end + 1);
  }

  //------------------------------------------------------------------
  // AI ANALYSIS
  //------------------------------------------------------------------
  Future<void> getAIDifficulty(String topic) async {
    setState(() => aiLoading = true);

    final prompt =
        """
Analyze study topic: "$topic".
Do NOT ask for clarification.
Return JSON:
{
  "difficulty":"Easy/Medium/Hard",
  "estimated_time":"X hours",
  "tip":"Short tip"
}
""";

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final jsonString = _extractJson(response.text!.trim());
      final parsed = jsonDecode(jsonString);

      showAICard(parsed);
    } catch (e) {}

    setState(() => aiLoading = false);
  }

  //------------------------------------------------------------------
  // POPUP
  //------------------------------------------------------------------
  void showAICard(Map result) {
    showDialog(
      context: context,
      useRootNavigator: true,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("AI Analysis"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Difficulty: ${result['difficulty']}"),
              Text("Estimated Time: ${result['estimated_time']}"),
              Text("Tip: ${result['tip']}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  //------------------------------------------------------------------
  // UI
  //------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final indent = 16.0 * widget.level;

    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              //----------------------------------------------------------------
              // TOPIC ROW
              //----------------------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.topicNode.title,
                      style: text.titleMedium,
                    ),
                  ),

                  // 🔥 DELETE TOPIC BUTTON
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: _deleteTopic,
                  ),

                  // AI FLASH
                  aiLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: Icon(Icons.flash_on, color: colors.primary),
                          onPressed: () =>
                              getAIDifficulty(widget.topicNode.title),
                        ),

                  IconButton(
                    icon: Icon(
                      expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                    ),
                    onPressed: _toggleExpand,
                  ),
                ],
              ),

              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: topicProgress,
                  minHeight: 8,
                ),
              ),

              //----------------------------------------------------------------
              // EXPANDED AREA
              //----------------------------------------------------------------
              if (expanded)
                isLoading
                    ? const CircularProgressIndicator()
                    : Column(
                        children: [
                          ...subtopics.map(
                            (sub) => ListTile(
                              leading: Checkbox(
                                value: sub.progress == 1.0,
                                onChanged: (_) => _toggleSubtopic(sub),
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(sub.title)),

                                  // ❌ DELETE SUBTOPIC BUTTON
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _deleteSubtopic(sub.title),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text("Add Subtopic"),
                            onPressed: _createSubtopic,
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
