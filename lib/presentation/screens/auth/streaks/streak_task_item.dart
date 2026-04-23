// lib/presentation/screens/auth/streaks/streak_task_item.dart

import 'package:flutter/material.dart';
import '../../../../core/services/streak_service.dart';
import '../../../../data/models/streak_model.dart';
import 'streak_heat_map_widget.dart';
import 'streak_rating_widget.dart';

class StreakTaskItem extends StatefulWidget {
  final StreakModel streak;
  final VoidCallback onRefresh;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const StreakTaskItem({
    super.key,
    required this.streak,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<StreakTaskItem> createState() => _StreakTaskItemState();
}

class _StreakTaskItemState extends State<StreakTaskItem> {
  final StreakService _service = StreakService();

  Map<DateTime, int> _dataset = {};
  bool _loading = true;

  int _currentStreak = 0;
  int _longestStreak = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant StreakTaskItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streak.days != widget.streak.days) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final ds = await _service.loadDataset(widget.streak.id);
    final curr = await _service.getCurrentStreak(widget.streak.id);
    final lng = await _service.getLongestStreak(widget.streak.id);

    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _dataset = ds;
          _currentStreak = curr;
          _longestStreak = lng;
          _loading = false;
        });
      }
    });
  }

  /// today's rating
  int _todayRating() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _dataset[today] ?? 0;
  }

  /// rating popup for today (FIXED)
  Future<void> _rateToday() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StreakRatingWidget(
            initialRating: _todayRating(),
            onSubmit: (rating) async {
              final ctx = context; // store context BEFORE async

              await _service.updateDayRating(
                streakId: widget.streak.id,
                rating: rating,
              );

              if (!mounted) return;
              Navigator.pop(ctx);

              await Future.delayed(const Duration(milliseconds: 50));

              await _load();

              if (!mounted) return;

              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.onRefresh();
              });
            },
          ),
        );
      },
    );
  }

  /// Edit rating of any date (FIXED)
  Future<void> _editDay(DateTime date) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // ❌ BLOCK editing past days
    if (date != today) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("You can rate only today")));
      return; // nothing happens
    }

    final key =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    final prev = widget.streak.days[key]?["rating"] ?? 0;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StreakRatingWidget(
            initialRating: prev,
            onSubmit: (rating) async {
              final ctx = context; // store context BEFORE async

              await _service.updateSpecificDayRating(
                streakId: widget.streak.id,
                date: date,
                rating: rating,
              );

              if (!mounted) return;
              Navigator.pop(ctx);

              await Future.delayed(const Duration(milliseconds: 50));

              await _load();

              if (!mounted) return;

              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.onRefresh();
              });
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ---------------- Header ----------------
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.streak.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: widget.onDelete,
                  icon: Icon(Icons.delete, color: cs.error),
                ),
              ],
            ),

            const SizedBox(height: 6),

            /// ---------------- Streak Counts ----------------
            Row(
              children: [
                Text("🔥 Current: $_currentStreak"),
                const SizedBox(width: 18),
                Text("🏆 Longest: $_longestStreak"),
              ],
            ),

            const SizedBox(height: 12),

            /// ---------------- Heatmap ----------------
            _loading
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : StreakHeatmapWidget(dataset: _dataset, onDayTap: _editDay),

            const SizedBox(height: 12),

            /// ---------------- Today Rating + Button ----------------
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _todayRating() == 0
                      ? "Today: Not rated"
                      : "Today: ${_todayRating()}",
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
                ),
                const SizedBox(width: 14),
                ElevatedButton.icon(
                  onPressed: _rateToday,
                  icon: const Icon(Icons.flag),
                  label: const Text("Rate Today"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
