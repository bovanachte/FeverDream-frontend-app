import "package:feverdream_frontend/pages/child_sensor_detail.dart";
import "package:feverdream_frontend/widgets/patient_card.dart";
import "package:flutter/material.dart";
/// ----------------------------------------------
/// HOME LIST (FEVER MONITOR) – TAB 0
/// ----------------------------------------------
class FeverMonitorPage extends StatelessWidget {
  const FeverMonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF1E1E1E),
            child: Row(
              children: const [
                Icon(Icons.thermostat, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  "Fever Monitor",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Icon(Icons.help_outline, color: Colors.white),
                SizedBox(width: 16),
                Icon(Icons.settings, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChildSensorDetailPage(),
                      ),
                    );
                  },
                  child: const PatientCard(
                    name: "Emma",
                    lastUpdated: "12 min ago",
                    temperature: 37.6,
                    trendIcon: Icons.arrow_upward,
                    isSelected: true,
                  ),
                ),
                const SizedBox(height: 12),
                const PatientCard(
                  name: "Sophia",
                  lastUpdated: "8 min ago",
                  temperature: 36.5,
                  trendIcon: Icons.arrow_forward,
                ),
                const SizedBox(height: 12),
                const PatientCard(
                  name: "Oliver",
                  lastUpdated: "5 min ago",
                  temperature: 38.7,
                  trendIcon: Icons.arrow_downward,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}