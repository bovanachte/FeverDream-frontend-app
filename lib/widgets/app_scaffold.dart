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
      // Wrap NavigationBar in a Theme to override text colors
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          // Define text style based on the state (selected vs unselected)
          labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>(
            (Set<MaterialState> states) {
              if (states.contains(MaterialState.selected)) {
                // Selected Text Color (Pink)
                return const TextStyle(
                  color: Color(0xFFFF4FD8), 
                  fontSize: 12, 
                  fontWeight: FontWeight.w600,
                );
              }
              // Unselected Text Color (White/Grey)
              return const TextStyle(
                color: Colors.white70, 
                fontSize: 12, 
                fontWeight: FontWeight.normal,
              );
            },
          ),
        ),
        child: NavigationBar(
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
              icon: Icon(Icons.question_mark_rounded),
              selectedIcon: Icon(Icons.question_mark_rounded, color: Color(0xFFFF4FD8)),
              label: "Help",
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_rounded),
              selectedIcon: Icon(Icons.chat_rounded, color: Color(0xFFFF4FD8)),
              label: "Chatbot",
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: Color(0xFFFF4FD8)),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}