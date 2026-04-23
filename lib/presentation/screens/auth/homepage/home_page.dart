import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    // 🔥 RESPONSIVE LAYOUT
    int crossAxisCount = 2;
    double cardAspectRatio = 1.2;

    if (width > 1300) {
      crossAxisCount = 4; // Desktop large screen
      cardAspectRatio = 1.4;
    } else if (width > 900) {
      crossAxisCount = 3; // Tablet / Web medium
    } else if (width < 500) {
      crossAxisCount = 1; // Small mobile
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Focus Goal Dashboard"), elevation: 1),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: crossAxisCount,
          childAspectRatio: cardAspectRatio,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _card(context, Icons.local_fire_department, "Streaks", "/streak"),
            _card(context, Icons.folder, "Projects", "/projects"),
            _card(context, Icons.track_changes, "Targets", "/target"),
            _card(context, Icons.menu_book, "FlashCards", "/flashcard"),
            _card(context, Icons.menu_book, "FlashCards AI", "/aiflashcard"),
            _card(context, Icons.web, "Web ScreenTime", "/web-screentime"),
            _card(context, Icons.settings, "Settings", "/settings"),
          ],
        ),
      ),
    );
  }

  /// 🔥 Single Card Widget
  Widget _card(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(20),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42),
              const SizedBox(height: 12),
              Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
