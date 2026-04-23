//overall_progress_project.dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/project_service.dart';
import '../../../widgets/add_item_dialog.dart';
import '../../../../data/models/project_model.dart';
import 'package:go_router/go_router.dart';

class OverallProgressPage extends StatefulWidget {
  const OverallProgressPage({super.key});

  @override
  State<OverallProgressPage> createState() => _OverallProgressPageState();
}

class _OverallProgressPageState extends State<OverallProgressPage> {
  final ProjectService _service = ProjectService();
  List<ProjectModel> projects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final fetched = await _service.fetchProjects();
    setState(() {
      projects = fetched;
      isLoading = false;
    });
  }

  Future<void> _createProject() async {
    await showAddItemDialog(
      context: context,
      title: "Create New Project",
      fields: ["Project Title"],
      onSubmit: (data) async {
        final title = data["Project Title"]!.trim();
        final newProject = ProjectModel(
          id: title.replaceAll(' ', '_').toLowerCase(),
          title: title,
          progress: 0.0,
          subjects: [],
        );
        await _service.createProject(newProject);
        await _loadProjects();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.text;

    return Scaffold(
      appBar: AppBar(
        title: const Text("All Projects"),
        backgroundColor: colors.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Project",
            onPressed: _createProject,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : projects.isEmpty
          ? Center(
              child: Text(
                "No projects available. Tap + to add one!",
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 40),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      project.title,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.push('/projects/subjects', extra: project);
                    },
                  ),
                );
              },
            ),
    );
  }
}
