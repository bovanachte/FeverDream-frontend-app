import "package:feverdream_frontend/pages/add_sensor_screen.dart";
import "package:feverdream_frontend/pages/home_view.dart";
import "package:flutter/material.dart";
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Define the pages for each tab here
  final List<Widget> _pages = const [
    HomeView(),       // Index 0: Your existing home content (defined below)
    Center(child: Text("Settings")), // Index 1: Placeholder for Settings
    Center(child: Text("Help")),     // Index 2: Placeholder for Help
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      
      // SWITCHER: Shows the correct page based on index
      body: _pages[_selectedIndex],
      
      // LOGIC: Only show FAB if we are on the Home tab (Index 0)
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const AddSensorScreen()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
      
      // LOGIC: Update index on tap
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
          NavigationDestination(
            icon: Icon(Icons.question_mark_rounded),
            selectedIcon: Icon(Icons.question_answer_rounded),
            label: "Help",
          )
        ],
      ),
    );
  }
}