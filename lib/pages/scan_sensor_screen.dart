import "package:feverdream_frontend/pages/sensor_placement_screen.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

/// Helper to navigate back to root home
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => HomeScreen()),
    (route) => false,
  );
}

_checkBluetoothState() {

}

_discoverSensors() {

}

_connectToSensor() {
  
}

class ScanSensorScreen extends StatelessWidget {
  const ScanSensorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AppScaffoldWithNav(
      selectedIndex: 1, // "Add" tab
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        // 1. Removed outer Padding here so header touches edges
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2. Inserted the Header Container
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
                    "Add Sensor",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // 3. Wrap the rest of the content in Expanded -> Padding
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16), // Padding moved here
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Step 1 Container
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
                                  "1. Scan Sensor",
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

                            // Scan Sensor Button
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
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const SensorPlacementScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Scan Sensor",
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
}
