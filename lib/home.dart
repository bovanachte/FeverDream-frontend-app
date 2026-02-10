import "package:feverdream_frontend/pages/add_sensor_screen.dart";
import "package:feverdream_frontend/pages/fever_monitor.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:flutter/material.dart";

/// ----------------------------------------------
/// MAIN HOME SHELL WITH NAVBAR
/// ----------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onNavTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onNavTapped,
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          FeverMonitorPage(),
          AddSensorSetupPage(), 
          AddPlaceholderPage(title: "Chatbot"),
          AddPlaceholderPage(title: "Profile"),
        ],
      ),
      // Alleen op Home-tab een floating action button om sensor toe te voegen
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFFF4FD8),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddSensorSetupPage(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

































/// ----------------------------------------------
/// PLACEHOLDER PAGES VOOR OVERIGE TABS
/// ----------------------------------------------
class AddPlaceholderPage extends StatelessWidget {
  final String title;

  const AddPlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "$title page",
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
