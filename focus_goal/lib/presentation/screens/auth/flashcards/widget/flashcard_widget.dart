import 'package:flutter/material.dart';

class FlashCardWidget extends StatefulWidget {
  final String front;
  final String back;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FlashCardWidget({
    super.key,
    required this.front,
    required this.back,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<FlashCardWidget> createState() => _FlashCardWidgetState();
}

class _FlashCardWidgetState extends State<FlashCardWidget> {
  bool showFront = true;

  @override
  Widget build(BuildContext context) {
    final text = showFront ? widget.front : widget.back;

    // Access Material 3 colors
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => showFront = !showFront),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(showFront),
              width: double.infinity,
              height: 220,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer, // Google recommended
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                text.isEmpty ? "(empty)" : text,
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer, // Google recommended
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // ----- ACTION BUTTONS -----
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: widget.onEdit,
              icon: const Icon(Icons.edit),
              label: const Text("Edit"),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.secondaryContainer,
                foregroundColor: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete),
              label: const Text("Delete"),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error, // Google recommended
                foregroundColor: colorScheme.onError, // Google recommended
              ),
            ),
          ],
        ),
      ],
    );
  }
}
