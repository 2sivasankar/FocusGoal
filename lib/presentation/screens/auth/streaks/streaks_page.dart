// lib/presentation/screens/auth/streaks/streaks_page.dart

import 'package:flutter/material.dart';
import '../../../../core/services/streak_service.dart';
import '../../../../data/models/streak_model.dart';
import 'streak_task_item.dart';

class StreaksPage extends StatefulWidget {
  const StreaksPage({super.key});

  @override
  State<StreaksPage> createState() => _StreaksPageState();
}

class _StreaksPageState extends State<StreaksPage> {
  final StreakService _service = StreakService();

  List<StreakModel> _streaks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

    try {
      final raw = await _service.fetchAllStreaksRaw();

      final all = raw.map((doc) {
        // doc is a map containing id and fields
        // StreakModel.fromMap expects (Map<String,dynamic> map, String id)
        final id = doc['id'] as String;
        return StreakModel.fromMap(doc, id);
      }).toList();

      if (!mounted) return;
      setState(() {
        _streaks = all;
        _loading = false;
      });
    } catch (e) {
      // handle error gracefully
      if (!mounted) return;
      setState(() {
        _streaks = [];
        _loading = false;
      });
      // optionally show a SnackBar
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load streaks: $e')));
    }
  }

  void _createNew() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Streak'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              final desc = descCtrl.text.trim();
              if (title.isEmpty) return;

              Navigator.pop(ctx);
              await _service.createStreak(title: title, description: desc);
              await _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _edit(StreakModel streak) {
    final titleCtrl = TextEditingController(text: streak.title);
    final descCtrl = TextEditingController(text: streak.description);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Streak'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              final desc = descCtrl.text.trim();
              if (title.isEmpty) return;

              Navigator.pop(ctx);
              await _service.editStreak(
                id: streak.id,
                title: title,
                description: desc,
              );
              await _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete streak?'),
        content: const Text('Are you sure you want to delete this streak?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteStreak(id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Streaks')),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNew,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _streaks.isEmpty
          ? const Center(child: Text('No streaks yet. Tap + to add one.'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _streaks.length,
                itemBuilder: (ctx, idx) {
                  final s = _streaks[idx];
                  return StreakTaskItem(
                    streak: s,
                    onRefresh: _load,
                    onEdit: () => _edit(s),
                    onDelete: () => _delete(s.id),
                  );
                },
              ),
            ),
    );
  }
}
