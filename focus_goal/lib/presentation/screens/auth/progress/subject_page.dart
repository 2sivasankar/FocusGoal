import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/project_service.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/progress_node_model.dart';
import '../../../widgets/add_item_dialog.dart';
import '../progress/subject_progress.dart';

class SubjectPage extends StatefulWidget {
  final ProjectModel project;

  const SubjectPage({super.key, required this.project});

  @override
  State<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage> {
  final ProjectService _service = ProjectService();
  List<ProgressNode> subjects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final fetched = await _service.fetchSubjects(widget.project.id);
      if (!mounted) return;
      setState(() {
        subjects = fetched;
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _createSubject() async {
    await showAddItemDialog(
      context: context,
      title: "Add New Subject",
      fields: ["Subject Title"],
      onSubmit: (data) async {
        final title = data["Subject Title"]!.trim();
        if (title.isEmpty) return;

        final newSubject = ProgressNode(title: title, progress: 0.0);

        try {
          await _service.addSubject(widget.project.id, newSubject);
          await _loadSubjects();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Error adding: $e")));
          }
        }
      },
    );
  }

  double get projectProgress {
    if (subjects.isEmpty) return 0.0;
    double total = 0.0;
    for (final s in subjects) {
      total += s.progress;
    }
    return total / subjects.length;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final progress = projectProgress;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.title),
        backgroundColor: colors.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Subject",
            onPressed: _createSubject,
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : subjects.isEmpty
          ? Center(
              child: Text(
                "No subjects yet. Tap + to add one!",
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // ---- PROJECT PROGRESS ----
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 100,
                              height: 100,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 8,
                                backgroundColor: colors.surfaceContainerHighest,
                                color: colors.primary,
                              ),
                            ),
                            Text(
                              "${(progress * 100).toStringAsFixed(0)}%",
                              style: text.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Project Progress",
                          style: text.titleMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---- SUBJECT LIST ----
                  ...subjects.map((subject) {
                    return SubjectProgress(
                      projectId: widget.project.id,
                      subjectTitle: subject.title,
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
