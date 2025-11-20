//main_layout.dart
import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';

class MainLayout extends StatelessWidget {
  final Widget mainContent;

  const MainLayout({super.key, required this.mainContent});

  @override
  Widget build(BuildContext context) {
    final bool isWideScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: isWideScreen
          ? null
          : AppBar(
              title: const Text("Focus Goal"),
              leading: Builder(
                builder: (context) {
                  return IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  );
                },
              ),
            ),
      drawer: isWideScreen
          ? null
          : const Drawer(
              child: SafeArea(
                child: SingleChildScrollView(child: Sidebar(isMobile: true)),
              ),
            ),

      body: Row(
        children: [
          if (isWideScreen) const Sidebar(),
          Expanded(child: mainContent),
        ],
      ),
    );
  }
}
