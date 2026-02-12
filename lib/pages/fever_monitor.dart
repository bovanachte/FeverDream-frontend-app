import "package:feverdream_frontend/pages/child_sensor_detail.dart";
import "package:feverdream_frontend/pages/help_guidance.dart";
import "package:feverdream_frontend/widgets/patient_card.dart";
import "package:feverdream_frontend/pages/settings_page.dart";
import "package:flutter/material.dart";

/// ----------------------------------------------
/// HOME LIST (FEVER MONITOR) – TAB 0
/// ----------------------------------------------
class FeverMonitorPage extends StatefulWidget {
  const FeverMonitorPage({super.key});

  @override
  State<FeverMonitorPage> createState() => _FeverMonitorPageState();
}

class _FeverMonitorPageState extends State<FeverMonitorPage> {
  @override
  void initState() {
    super.initState();
    // Show alert dialog after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showFeverAlert();
    });
  }

  void _showFeverAlert() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with title and close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Fever Alert",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Alert message
                const Text(
                  "Emma's fever is rising too fast",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),

                // Noted button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4D6BFF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      "Noted",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF1E1E1E),
            child:Row(
  children: [
    const Icon(Icons.thermostat, color: Colors.white),
    const SizedBox(width: 8),
    const Text(
      "Fever Monitor",
      style: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    const Spacer(),
    const SizedBox(width: 4),
    IconButton(
      icon: const Icon(Icons.settings, color: Colors.white),
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const SettingsPage(),
          ),
        );
      },
    ),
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
                    isSelected: false,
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
