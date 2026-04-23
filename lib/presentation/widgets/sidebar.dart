import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/extensions/context_extensions.dart';

class Sidebar extends StatefulWidget {
  final bool isMobile;
  const Sidebar({super.key, this.isMobile = false});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  int selectedIndex = 0;
  bool isCollapsed = false;

  final List<String> routes = [
    '/home',
    '/master-plan',
    '/streak',
    '/projects',
    '/target',
    '/flashcard',
    '/aiflashcard',
    '/settings',
    '/web-screentime',
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.isMobile) {
      return _buildMobileSidebar(context);
    }
    return _buildDesktopSidebar(context);
  }

  Widget _buildDesktopSidebar(BuildContext context) {
    // your entire NavigationRail code here (unchanged)

    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = routes.indexWhere((r) => location.startsWith(r));
    final selectedIndex = currentIndex == -1 ? 0 : currentIndex;
    // 🎯 VARIABLES (Cleaner UI code)
    final colors = context.colors;
    final text = context.text;

    final onSurface = colors.onSurface;
    final onSurfaceVariant = colors.onSurfaceVariant;
    final primary = colors.primary;
    final background = colors.surfaceContainerHighest;

    final titleStyle = text.headlineSmall?.copyWith(
      color: onSurface,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.5,
    );

    final labelStyle = text.bodyMedium?.copyWith(color: onSurface);

    final bool extended = !isCollapsed;

    return NavigationRail(
      extended: extended,

      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,

      selectedIndex: selectedIndex,

      backgroundColor: background,
      indicatorColor: context.colors.primary.withValues(alpha: 0.20),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      minWidth: 60,
      groupAlignment: -1.0,

      onDestinationSelected: (index) {
        context.go(routes[index]);
        if (widget.isMobile) Navigator.pop(context);
      },

      leading: Column(
        children: [
          const SizedBox(height: 20),

          // ⭐ FG Logo
          Text("FG", style: titleStyle),

          const SizedBox(height: 20),

          IconButton(
            icon: Icon(
              isCollapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
              color: onSurface,
              size: 18,
            ),
            onPressed: () => setState(() => isCollapsed = !isCollapsed),
          ),
        ],
      ),

      destinations: [
        _navItem(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: "Home",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.event_note,
          selectedIcon: Icons.event,
          label: "Master plan",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.local_fire_department_outlined,
          selectedIcon: Icons.local_fire_department,
          label: "Streaks",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.folder_outlined,
          selectedIcon: Icons.folder,
          label: "Projects",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.track_changes_outlined,
          selectedIcon: Icons.track_changes,
          label: "Target",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          label: "FlashCards",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          label: "Flas Ai",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings,
          label: "Settings",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
        _navItem(
          icon: Icons.web_outlined,
          selectedIcon: Icons.web,
          label: "web screen time",
          labelStyle: labelStyle,
          iconColor: onSurfaceVariant,
          selectedColor: primary,
        ),
      ],
    );
  }

  NavigationRailDestination _navItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required TextStyle? labelStyle,
    required Color iconColor,
    required Color selectedColor,
  }) {
    return NavigationRailDestination(
      icon: Icon(icon, color: iconColor),
      selectedIcon: Icon(selectedIcon, color: selectedColor),
      label: Text(label, style: labelStyle),
    );
  }
}

Widget _buildMobileSidebar(BuildContext context) {
  final colors = context.colors;
  final text = context.text;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 30),

      Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          "FG",
          style: text.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
      ),

      _mobileTile(context, Icons.home, "Home", "/home"),
      _mobileTile(context, Icons.event, "Master Plan", "/master-plan"),

      _mobileTile(context, Icons.local_fire_department, "Streaks", "/streak"),
      _mobileTile(context, Icons.folder, "Projects", "/projects"),
      _mobileTile(context, Icons.track_changes, "Target", "/target"),
      _mobileTile(context, Icons.menu_book, "FlashCards", "/flashcard"),
      _mobileTile(context, Icons.menu_book, "FlashCards Ai", "/aiflashcard"),
      _mobileTile(context, Icons.web, "web screen time", "/web-screentime"),
      _mobileTile(context, Icons.settings, "Settings", "/settings"),
    ],
  );
}

ListTile _mobileTile(
  BuildContext context,
  IconData icon,
  String label,
  String route,
) {
  return ListTile(
    leading: Icon(icon),
    title: Text(label),
    onTap: () {
      context.go(route);
      Navigator.pop(context);
    },
  );
}
