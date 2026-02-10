import "package:feverdream_frontend/widgets/helptile.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";

/// ----------------------------------------------
/// HELP & GUIDANCE PAGE  (via ?-icon op Home)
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

class HelpGuidancePage extends StatelessWidget {
  const HelpGuidancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),
            const Text(
              "Help & Guidance Screen",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "This app helps you track fever and seizures. "
                "It does not replace your doctor or emergency services.",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            HelpTile(
              icon: Icons.warning_amber_rounded,
              iconColor: Colors.orangeAccent,
              title: "Urgent help",
              onTap: () {
                // TODO: open urgent help info
              },
            ),
            const SizedBox(height: 10),
            HelpTile(
              icon: Icons.show_chart,
              iconColor: Colors.lightBlueAccent,
              title: "How to read the graphs",
              onTap: () {
                // TODO: open graphs help
              },
            ),
            const SizedBox(height: 10),
            HelpTile(
              icon: Icons.help_outline,
              iconColor: Colors.pinkAccent,
              title: "About fever & seizures",
              onTap: () {
                // TODO: open info
              },
            ),
            const SizedBox(height: 24),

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
                  // TODO: open chatbot / assistant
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
    );
  }
}

