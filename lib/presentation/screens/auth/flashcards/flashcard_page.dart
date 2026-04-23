//flashcard.page
import 'package:flutter/material.dart';
import '../../../../core/services/flashcard_service.dart';
import '../../../../data/models/flashcard/flash_card_model.dart';
import '../flashcards/widget/flashcard_widget.dart';
import '../../../widgets/add_item_dialog.dart';

class FlashCardPage extends StatefulWidget {
  const FlashCardPage({super.key});

  @override
  State<FlashCardPage> createState() => _FlashCardPageState();
}

class _FlashCardPageState extends State<FlashCardPage> {
  final FlashcardService flashcardService = FlashcardService();
  int currentIndex = 0;

  void _editFlashcard(FlashcardModel card) {
    showAddItemDialog(
      context: context,
      title: "Edit Flashcard",
      fields: ["Front", "Back"],
      initialValues: {"Front": card.front, "Back": card.back},
      actionText: "Save",
      onSubmit: (data) async {
        await flashcardService.updateFlashcard(
          card.id,
          data["Front"]!,
          data["Back"]!,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: AppBar(
        backgroundColor: colors.primaryContainer,
        title: Text(
          "Flash Cards",
          style: TextStyle(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        child: const Icon(Icons.add),
        onPressed: () {
          showAddItemDialog(
            context: context,
            title: "Add Flashcard",
            fields: ["Front", "Back"],
            onSubmit: (data) async {
              await flashcardService.addFlashcard(
                data["Front"]!,
                data["Back"]!,
              );
            },
          );
        },
      ),

      body: StreamBuilder<List<FlashcardModel>>(
        stream: flashcardService.getFlashcards(),
        initialData: const [],
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: TextStyle(color: colors.error),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final cards = snapshot.data ?? [];

          if (cards.isEmpty) {
            currentIndex = 0;
            return Center(
              child: Text(
                "No Flashcards Yet",
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          if (currentIndex >= cards.length) currentIndex = 0;
          if (currentIndex < 0) currentIndex = 0;

          final card = cards[currentIndex];

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FlashCardWidget(
                  front: card.front,
                  back: card.back,
                  onEdit: () => _editFlashcard(card),
                  onDelete: () async {
                    await flashcardService.deleteFlashcard(card.id);
                  },
                ),

                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.secondaryContainer,
                        foregroundColor: colors.onSecondaryContainer,
                      ),
                      onPressed: () {
                        setState(() {
                          if (currentIndex > 0) currentIndex--;
                        });
                      },
                      child: const Text("Prev"),
                    ),

                    const SizedBox(width: 15),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.secondaryContainer,
                        foregroundColor: colors.onSecondaryContainer,
                      ),
                      onPressed: () {
                        setState(() {
                          if (currentIndex < cards.length - 1) currentIndex++;
                        });
                      },
                      child: const Text("Next"),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
