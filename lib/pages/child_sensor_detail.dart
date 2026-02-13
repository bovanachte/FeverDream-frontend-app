import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/pages/add_event_page.dart";
import "package:feverdream_frontend/pages/child_profile_page.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/widgets/info_card.dart";
import "package:feverdream_frontend/widgets/range_chip.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

/// ----------------------------------------------
/// Helper om vanaf subpagina's terug te keren naar Home
/// ----------------------------------------------
void _openRootHome(BuildContext context, {int index = 0}) {
  // Navigate to the selected tab first
  HomeScreen.navigateToTab(index);
  // Then pop back to the HomeScreen
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// ----------------------------------------------
/// CHILD DETAIL PAGE (WORDT GEOPEND VAN EMMA)
/// ----------------------------------------------
class ChildSensorDetailPage extends StatefulWidget {
  const ChildSensorDetailPage({super.key});

  @override
  State<ChildSensorDetailPage> createState() => _ChildSensorDetailPageState();
}

class _ChildSensorDetailPageState extends State<ChildSensorDetailPage> {
  String _selectedRange = "24 h";

  _fetchSensorTemperature() {

  }

  _plotTemperatureGraph() {

  }

  _filterTemperatureData() {

  }

  _fetchEvents() {

  }

  _fetchChildInfo() {

  }

  _fetchSensorStatus() {
    
  }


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
                    "Child Sensor Detail",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 4),
                children: [
                  // Header card
                  Container(
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Emma Johnson",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Age 4 · Romper: Torso",
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Connected",
                              style: TextStyle(
                                color: Color(0xFF7CFC7C),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Temperature big card
                  Container(
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 24, horizontal: 16),
                    child: Column(
                      children: [
                        Text(
                          "37.6°C",
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Rising slowly",
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Graph placeholder
                  Container(
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          height: 120,
                          alignment: Alignment.center,
                          child: const Text(
                            "Graph placeholder",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            RangeChip(
                              label: "1 h",
                              selected: _selectedRange == "1 h",
                              onTap: () => setState(() => _selectedRange = "1 h"),
                            ),
                            RangeChip(
                              label: "6 h",
                              selected: _selectedRange == "6 h",
                              onTap: () => setState(() => _selectedRange = "6 h"),
                            ),
                            RangeChip(
                              label: "24 h",
                              selected: _selectedRange == "24 h",
                              onTap: () => setState(() => _selectedRange = "24 h"),
                            ),
                            RangeChip(
                              label: "3 d",
                              selected: _selectedRange == "3 d",
                              onTap: () => setState(() => _selectedRange = "3 d"),
                            ),
                            RangeChip(
                              label: "1 week",
                              selected: _selectedRange == "1 week",
                              onTap: () => setState(() => _selectedRange = "1 week"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.medication_outlined,
                    title: "Nurofen 7.5 ml – 17:00",
                    color: const Color(0xFFFFC94D),
                  ),
                  const SizedBox(height: 8),
                  const InfoCard(
                    icon: Icons.warning_amber_rounded,
                    title:
                        "Twitching arms and legs – 1 min, child sleepy afterwards",
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      // Child profile button
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: c.accentPink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ChildProfilePage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Child Profile",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Add event button
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: c.buttonPink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AddEventPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Add event",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
