// lib/presentation/screens/auth/streaks/streak_rating_widget.dart

import 'package:flutter/material.dart';

class StreakRatingWidget extends StatefulWidget {
  final int initialRating;
  final ValueChanged<int> onSubmit;

  const StreakRatingWidget({
    super.key,
    required this.initialRating,
    required this.onSubmit,
  });

  @override
  State<StreakRatingWidget> createState() => _StreakRatingWidgetState();
}

class _StreakRatingWidgetState extends State<StreakRatingWidget> {
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "How was your performance?",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),

        // ⭐ RadioListTile is SAFE and NOT deprecated
        RadioGroup<int>(
          groupValue: _selected,
          onChanged: (value) {
            setState(() => _selected = value!);
          },
          child: Column(
            children: [
              RadioMenuButton<int>(
                value: 1,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v!),
                child: const Text("Poor"),
              ),
              RadioMenuButton<int>(
                value: 2,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v!),
                child: const Text("Not Bad"),
              ),
              RadioMenuButton<int>(
                value: 3,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v!),
                child: const Text("Good"),
              ),
              RadioMenuButton<int>(
                value: 4,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v!),
                child: const Text("Excellent"),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        ElevatedButton(
          onPressed: () => widget.onSubmit(_selected),
          child: const Text("Submit"),
        ),
      ],
    );
  }
}
