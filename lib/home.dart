import "package:feverdream_frontend/pages/fever_monitor.dart";
import "package:feverdream_frontend/pages/chatbot_page.dart";
import "package:feverdream_frontend/pages/help_guidance.dart";
import "package:feverdream_frontend/pages/parent_profile_page.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

/// ----------------------------------------------
/// MAIN HOME SHELL WITH NAVBAR
/// ----------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Globale key om van buitenaf tabs te kunnen wisselen
  static final navigatorKey = GlobalKey<_HomeScreenState>();

  static void navigateToTab(int index) {
    navigatorKey.currentState?.navigateToTab(index);
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _profileRefreshKey = 0;

  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
      // Refresh ParentProfilePage when navigating to it
      if (index == 3) {
        _profileRefreshKey++;
      }
    });
  }

  void navigateToTab(int index) {
    _onNavTapped(index);
  }

  Widget _tab(int index, Widget child) {
    final visible = _selectedIndex == index;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 100),
      opacity: visible ? 1.0 : 0.0,
      child: IgnorePointer(ignoring: !visible, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onNavTapped,
      body: Stack(
        children: [
          _tab(0, const FeverMonitorPage()),
          _tab(1, const HelpGuidancePage()),
          _tab(2, const ChatbotPage()),
          _tab(3, ParentProfilePage(key: ValueKey(_profileRefreshKey))),
        ],
      ),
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
    final c = AppColors.of(context);
    return Center(
      child: Text(
        "$title page",
        style: TextStyle(color: c.textPrimary),
      ),
    );
  }
}
