import "package:feverdream_frontend/widgets/bullet_text.dart";
import "package:feverdream_frontend/widgets/child_section.dart";
import "package:feverdream_frontend/widgets/child_tag.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom‑nav‑item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}

class ChildProfilePage extends StatelessWidget {
  const ChildProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: 0, // inhoudelijk bij "Home"
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),
            const Text(
              "Child Profile",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),

            // Avatar + naam
            Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFFC1E5),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "EJ",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Emma Johnson",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Age: 4 years | Weight: 16 kg",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                const Wrap(
                  spacing: 8,
                  children: [
                    ChildTag(label: "History of febrile seizures"),
                    ChildTag(label: "Premature birth"),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            const ChildSection(
              title: "Fever Profile",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BulletText(
                    text: "Tends to spike in the evening (17–22 h).",
                  ),
                  SizedBox(height: 4),
                  BulletText(
                    text:
                        "Temperature often drops about 20 minutes after medication.",
                  ),
                  SizedBox(height: 4),
                  BulletText(
                    text: "Higher risk days after vaccination.",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            const ChildSection(
              title: "Last Week's Statistics",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Fever Days: 3",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Seizures: 1",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Medication Doses: 5",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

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
                  // TODO: share report with doctor
                },
                child: const Text(
                  "Share report with doctor",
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






