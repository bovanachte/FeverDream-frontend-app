import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/widgets/placement_chip.dart";
import "package:feverdream_frontend/widgets/rounded_static_field.dart";
import "package:feverdream_frontend/widgets/step_header.dart";
import "package:flutter/material.dart";
/// ----------------------------------------------
/// ADD SENSOR SETUP PAGE  (TAB 1: "Add")
/// ----------------------------------------------
/// 

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom‑nav‑item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}

class AddSensorSetupPage extends StatefulWidget {
  const AddSensorSetupPage({super.key});

  @override
  State<AddSensorSetupPage> createState() => _AddSensorSetupPageState();
}

class _AddSensorSetupPageState extends State<AddSensorSetupPage> {
  String _placement = "Torso";
  bool _seizureDetection = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),
            const Text(
              "Add Sensor",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),

            // 1. Scan Sensor
            StepHeader(number: "1.", title: "Scan Sensor"),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC1E5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  // TODO: scan sensor
                },
                child: const Text(
                  "Scan Sensor",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Assign to Child
            StepHeader(number: "2.", title: "Assign to Child"),
            const SizedBox(height: 8),
            const RoundedStaticField(text: "Select Child"),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8EC3FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  // TODO: create new child profile
                },
                child: const Text(
                  "Create New Child Profile",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 3. Placement
            StepHeader(number: "3.", title: "Placement"),
            const SizedBox(height: 12),

            // Dummy romper illustratie
            Container(
              height: 180,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                "Romper illustration",
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PlacementChip(
                  label: "Torso",
                  selected: _placement == "Torso",
                  onTap: () => setState(() => _placement = "Torso"),
                ),
                const SizedBox(width: 8),
                PlacementChip(
                  label: "Arm",
                  selected: _placement == "Arm",
                  onTap: () => setState(() => _placement = "Arm"),
                ),
                const SizedBox(width: 8),
                PlacementChip(
                  label: "Leg",
                  selected: _placement == "Leg",
                  onTap: () => setState(() => _placement = "Leg"),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Switch(
                  value: _seizureDetection,
                  activeColor: const Color(0xFFFFC1E5),
                  onChanged: (val) =>
                      setState(() => _seizureDetection = val),
                ),
                const Expanded(
                  child: Text(
                    "Use this sensor for seizure motion detection\n(24/7 monitoring)",
                    style:
                        TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "This app supports parents, but does not replace emergency medical care.",
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC1E5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  // TODO: finish setup
                  _openRootHome(context, index: 0);
                },
                child: const Text(
                  "Finish Setup",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}