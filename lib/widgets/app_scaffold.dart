import "package:flutter/material.dart";
/// ----------------------------------------------
/// HERBRUIKBARE SCAFFOLD MET NAVBAR
/// ----------------------------------------------
class AppScaffoldWithNav extends StatelessWidget {
  final int selectedIndex;
  final Widget body;
  final void Function(int) onDestinationSelected;
  final FloatingActionButton? floatingActionButton;

  const AppScaffoldWithNav({
    super.key,
    required this.selectedIndex,
    required this.body,
    required this.onDestinationSelected,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1E1E1E),
        selectedIndex: selectedIndex,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFFFF4FD8)),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon:
                Icon(Icons.add_circle, color: Color(0xFFFF4FD8)),
            label: "Add",
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon:
                Icon(Icons.chat_bubble, color: Color(0xFFFF4FD8)),
            label: "Chatbot",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFFFF4FD8)),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}