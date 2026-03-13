import "dart:convert";

import "package:feverdream_frontend/config/api_config.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "package:http/http.dart" as http;

/// Helper to navigate back to root home
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => HomeScreen()),
    (route) => false,
  );
}

class SensorPlacementScreen extends StatefulWidget {
  final int childId;
  final int sensorId;

  const SensorPlacementScreen({
    super.key,
    required this.childId,
    required this.sensorId,
  });

  @override
  State<SensorPlacementScreen> createState() => _SensorPlacementScreenState();
}

class _SensorPlacementScreenState extends State<SensorPlacementScreen> {

  String _placement = "Torso";
  bool _seizureDetection = false;
  bool _saving = false;

  Future<void> _finishSetup() async {
    setState(() => _saving = true);
    try {
      await http.patch(
        Uri.parse("$kBackendBaseUrl/sensors/${widget.sensorId}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"placement": _placement}),
      );
    } catch (e) {
      debugPrint("Failed to save sensor placement: $e");
    }
    if (!mounted) return;
    _openRootHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AppScaffoldWithNav(
      selectedIndex: 1, // "Add" tab
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    "Placement",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Step 2 Container
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: c.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with checkmark
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "2. Placement",
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: c.buttonPink,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // --- IMAGE REPLACEMENT START ---
                            Expanded(
                              child: Center(
                                child: Container(
                                  constraints:
                                      const BoxConstraints(maxHeight: 250),
                                  child: Image.asset(
                                    "assets/images/baby_placement.png",
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            // --- IMAGE REPLACEMENT END ---

                            const SizedBox(height: 20),

                            // Placement Selection Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildPlacementButton("Torso"),
                                const SizedBox(width: 12),
                                _buildPlacementButton("Arm"),
                                const SizedBox(width: 12),
                                _buildPlacementButton("Leg"),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Seizure Detection Toggle
                            Row(
                              children: [
                                Switch(
                                  value: _seizureDetection,
                                  activeTrackColor: c.buttonPink,
                                  onChanged: (val) =>
                                      setState(() => _seizureDetection = val),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Use this sensor for seizure motion detection\n(24/7 monitoring)",
                                    style: TextStyle(
                                      color: c.textPrimary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Disclaimer
                            Text(
                              "This app supports parents, but does not replace emergency medical care.",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 11,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),

                            // Finish Setup Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: c.buttonPink,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                                onPressed: _saving ? null : _finishSetup,
                                child: Text(
                                  _saving ? "Saving..." : "Finish Setup",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlacementButton(String label) {
    final c = AppColors.of(context);
    final isSelected = _placement == label;
    return GestureDetector(
      onTap: () => setState(() => _placement = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB8D4FF) : c.inputFieldBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : c.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
