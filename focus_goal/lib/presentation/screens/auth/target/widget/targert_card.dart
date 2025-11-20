///home/sivasankar/e4/sem1/MajorProject/FocusGoal/focus_goal/lib/presentation/screens/auth/target/widget/targert_card.dart
library;

import 'package:flutter/material.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../data/models/target/target_model.dart';

class TargetCard extends StatelessWidget {
  final TargetModel model;
  final VoidCallback onDelete;

  const TargetCard({super.key, required this.model, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: context.colors.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        title: Text(
          model.title,
          style: context.text.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          "${model.daysLeft()} days left",
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.primary,
          ),
        ),

        // delete button
        trailing: IconButton(
          icon: Icon(Icons.delete, color: context.colors.error),
          onPressed: onDelete,
        ),

        // circular badge on leading
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: context.colors.primaryContainer,
          child: Text(
            model.daysLeft().toString(),
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
