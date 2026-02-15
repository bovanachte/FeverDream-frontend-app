import "package:flutter/material.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";

/// ----------------------------------------------
/// HELP & GUIDANCE PAGE  (via ?-icon op Home)
/// ----------------------------------------------
///

class HelpGuidancePage extends StatefulWidget {
  const HelpGuidancePage({super.key});

  @override
  State<HelpGuidancePage> createState() => _HelpGuidancePageState();
}

class _HelpGuidancePageState extends State<HelpGuidancePage> {
  int? _expandedTileIndex;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  _contactSupport() {
    
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            color: c.headerBackground,
            child: Row(
              children: [
                Icon(Icons.help_outline, color: c.textPrimary),
                const SizedBox(width: 8),
                Text(
                  "Help & Guidance",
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

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "This app helps you track fever and seizures. "
                "It does not replace your doctor or emergency services.",
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            _buildExpandableTile(
              index: 0,
              icon: Icons.warning_amber_rounded,
              iconColor: Colors.orangeAccent,
              title: "Urgent help",
              content: "In case of emergency, always call emergency services (112/911).\n\n"
                  "Signs that require immediate medical attention:\n"
                  "• Temperature above 40°C (104°F)\n"
                  "• Seizure lasting more than 5 minutes\n"
                  "• Difficulty breathing\n"
                  "• Unusual drowsiness or confusion",
            ),
            const SizedBox(height: 10),
            _buildExpandableTile(
              index: 1,
              icon: Icons.show_chart,
              iconColor: Colors.lightBlueAccent,
              title: "How to read the graphs",
              content: "Temperature graphs show your child's temperature over time.\n\n"
                  "• Orange dots: Temperature readings\n"
                  "• Time ranges: Select 1h, 6h, 24h, 3d, or 1 week\n"
                  "• Trend arrows: Show if temperature is rising, falling, or stable\n\n"
                  "Tap on any data point for more details.",
            ),
            const SizedBox(height: 10),
            _buildExpandableTile(
              index: 2,
              icon: Icons.help_outline,
              iconColor: Colors.pinkAccent,
              title: "About fever & seizures",
              content: "Fever is the body's natural response to infection.\n\n"
                  "Normal temperature: 36.5-37.5°C (97.7-99.5°F)\n"
                  "Mild fever: 37.5-38.5°C (99.5-101.3°F)\n"
                  "High fever: Above 38.5°C (101.3°F)\n\n"
                  "Febrile seizures occur in some children with high fever. "
                  "They usually last less than 5 minutes and are not harmful, "
                  "but should always be discussed with a doctor.",
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.buttonBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  // Navigate to chatbot tab (index 2)
                  HomeScreen.navigateToTab(2);
                },
                child: const Text(
                  "Ask the assistant",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                // TODO: contact support
              },
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Contact support",
                  style: TextStyle(
                    color: Colors.pinkAccent,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
                ],
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildExpandableTile({
    required int index,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    final c = AppColors.of(context);
    final isExpanded = _expandedTileIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _expandedTileIndex = isExpanded ? null : index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.inputFieldBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: c.textSecondary,
                ),
              ],
            ),
            if (isExpanded) ...[
              const SizedBox(height: 12),
              Text(
                content,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
