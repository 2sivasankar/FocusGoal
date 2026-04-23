//ai_generated_flashcard_page.dart
import 'package:flutter/material.dart';
import 'package:focus_goal/presentation/screens/auth/flashcards/widget/flashcard_widget.dart';
import '../../../../core/services/ai_flashcard_service.dart';

class AIGenerateFlashcardsPage extends StatefulWidget {
  const AIGenerateFlashcardsPage({super.key});

  @override
  State<AIGenerateFlashcardsPage> createState() =>
      _AIGenerateFlashcardsPageState();
}

class _AIGenerateFlashcardsPageState extends State<AIGenerateFlashcardsPage> {
  final _controller = TextEditingController();
  final aiService = AiFlashcardService();

  bool loading = false;
  List<Map<String, String>> generated = [];
  void _editGeneratedCard(int index) {
    final card = generated[index];

    final frontCtrl = TextEditingController(text: card["front"]);
    final backCtrl = TextEditingController(text: card["back"]);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Flashcard"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frontCtrl,
              decoration: const InputDecoration(labelText: "Front"),
            ),
            TextField(
              controller: backCtrl,
              decoration: const InputDecoration(labelText: "Back"),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () {
              setState(() {
                generated[index] = {
                  "front": frontCtrl.text,
                  "back": backCtrl.text,
                };
              });
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("AI Flashcard Generator")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Enter topic or paste text",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading
                  ? null
                  : () async {
                      setState(() => loading = true);
                      generated = await aiService.generateFlashcards(
                        _controller.text,
                      );
                      setState(() => loading = false);
                    },
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Generate Flashcards"),
            ),

            const SizedBox(height: 20),

            if (generated.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: generated.length,
                  itemBuilder: (context, index) {
                    final card = generated[index];
                    return Column(
                      children: [
                        FlashCardWidget(
                          front: card["front"]!,
                          back: card["back"]!,
                          onEdit: () => _editGeneratedCard(index),
                          onDelete: () {
                            setState(() => generated.removeAt(index));
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    );
                  },
                ),
              ),

            if (generated.isNotEmpty)
              ElevatedButton(
                onPressed: () async {
                  await aiService.addFlashcardsBatch(generated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Flashcards saved!")),
                  );
                  setState(() => generated = []);
                },
                child: const Text("Save All to Flashcards"),
              ),
          ],
        ),
      ),
    );
  }
}
