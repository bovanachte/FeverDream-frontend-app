import "package:feverdream_frontend/theme/app_colors.dart";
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
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.scaffoldBackground,
      body: body,
      floatingActionButton: floatingActionButton,
      // Wrap NavigationBar in a Theme to override text colors
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          // Define text style based on the state (selected vs unselected)
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.selected)) {
                // Selected Text Color (Pink)
                return TextStyle(
                  color: c.accentPink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                );
              }
              // Unselected Text Color
              return TextStyle(
                color: c.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              );
            },
          ),
        ),
        child: NavigationBar(
          backgroundColor: c.navBarBackground,
          selectedIndex: selectedIndex,
          indicatorColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: onDestinationSelected,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: c.textSecondary),
              selectedIcon: Icon(Icons.home, color: c.accentPink),
              label: "Home",
            ),
            NavigationDestination(
              icon: Icon(Icons.question_mark_rounded, color: c.textSecondary),
              selectedIcon: Icon(Icons.question_mark_rounded, color: c.accentPink),
              label: "Help",
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_rounded, color: c.textSecondary),
              selectedIcon: Icon(Icons.chat_rounded, color: c.accentPink),
              label: "Chatbot",
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: c.textSecondary),
              selectedIcon: Icon(Icons.person, color: c.accentPink),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}
