import "package:feverdream_frontend/widgets/child_section.dart";
import "package:feverdream_frontend/widgets/child_tag.dart";
import "package:feverdream_frontend/pages/scan_sensor_screen.dart";
import "package:feverdream_frontend/pages/sensor_details_page.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom-nav-item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  // Navigate to the selected tab first
  HomeScreen.navigateToTab(index);
  // Then pop back to the HomeScreen
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class ChildProfilePage extends StatefulWidget {
  const ChildProfilePage({super.key});

  @override
  State<ChildProfilePage> createState() => _ChildProfilePageState();
}

class _ChildProfilePageState extends State<ChildProfilePage> {
  // TODO: Replace with actual backend logic later
  bool hasLinkedSensor = true; // Set to false to see the add sensor button

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Child Profile",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [

            // Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // Avatar/Illustration
                  ClipOval(
                    child: Image.asset(
                      'assets/images/child.png',
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Emma Johnson",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Code: emmaJohnson_189118919",
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Age: 4 years | Weight: 16 kg",
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 8,
                    children: [
                      ChildTag(label: "History of febrile seizures"),
                      ChildTag(label: "Premature birth"),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Fever Profile Section
            ChildSection(
              title: "Fever Profile",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFeverProfileItem(
                    Icons.access_time,
                    "Tends to spike in the evening (17–22 h)",
                  ),
                  const SizedBox(height: 8),
                  _buildFeverProfileItem(
                    Icons.medication,
                    "Temperature often drops about 20 minutes after medication",
                  ),
                  const SizedBox(height: 8),
                  _buildFeverProfileItem(
                    Icons.calendar_today,
                    "Higher risk days after vaccination",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Share Report Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.buttonBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  // TODO: share report with doctor
                },
                child: const Text(
                  "Share report with doctor",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Last Week's Statistics
            ChildSection(
              title: "Last Week's Statistics",
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    "Fever Days: 3",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    "Seizures: 1",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    "Medication Doses: 5",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Linked Accounts
            ChildSection(
              title: "Linked Accounts",
              child: Row(
                children: [
                  _buildAccountCircle("EJ", c.buttonPink),
                  const SizedBox(width: 12),
                  _buildAccountCircle("AJ", const Color(0xFFB8D4FF)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Linked Sensors - conditional display
            ChildSection(
              title: "Linked Sensors",
              child: hasLinkedSensor
                  ? SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB8D4FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SensorDetailsPage(),
                            ),
                          );
                        },
                        child: const Text(
                          "Sensor AEFG",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB8D4FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ScanSensorScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Colors.black,
                          size: 24,
                        ),
                        label: const Text(
                          "Add Sensor",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for fever profile items with icons
  Widget _buildFeverProfileItem(IconData icon, String text) {
    final c = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFFFF8EC3),
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // Helper method for account circles
  Widget _buildAccountCircle(String initials, Color color) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

