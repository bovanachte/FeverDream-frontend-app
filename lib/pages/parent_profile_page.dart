import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/pages/child_profile_page.dart";

class ParentProfilePage extends StatefulWidget {
  const ParentProfilePage({super.key});

  @override
  State<ParentProfilePage> createState() => _ParentProfilePageState();
}

class _ParentProfilePageState extends State<ParentProfilePage> {
  String preferredLanguage = "English";
  String temperatureUnit = "°C";
  bool summaryEmails = true;

  bool pushNotif = true;
  bool emailNotif = true;
  String quietHours = "22:00 - 07:00";

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 4),
          const Text(
            "Parent Profile",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),

          // Header met avatar
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF8EC3FF),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "EJ",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Erika Johnson",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Mother",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Phone: (123) 456-7890",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        "Email: erika.j@example.com",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // My children – Emma klikbaar naar ChildProfilePage
          _ParentSection(
            title: "My Children",
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ChildProfilePage(),
                        ),
                      );
                    },
                    child: const _ChildCardSmall(
                      name: "Emma",
                      age: "Age 4",
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _ChildCardSmall(name: "Sophia", age: "Age 7"),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _ChildCardSmall(name: "Oliver", age: "Age 7"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _ParentSection(
            title: "Care Preferences",
            child: Column(
              children: [
                DropdownRow(
                  label: "Preferred Language",
                  value: preferredLanguage,
                  onTap: () {
                    // TODO: change language
                  },
                ),
                const SizedBox(height: 8),
                DropdownRow(
                  label: "Temperature Unit",
                  value: temperatureUnit,
                  onTap: () {
                    // TODO: change unit
                  },
                ),
                const SizedBox(height: 8),
                LabeledField(
                  label: "Emergency Contact",
                  trailingText: "Contact Name",
                  onTap: () {
                    // TODO: choose contact
                  },
                ),
                const SizedBox(height: 8),
                ToggleRow(
                  label: "Summary Emails",
                  value: summaryEmails,
                  onChanged: (v) =>
                      setState(() => summaryEmails = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _ParentSection(
            title: "Notifications for Me",
            child: Column(
              children: [
                ToggleRow(
                  label: "Push",
                  value: pushNotif,
                  onChanged: (v) => setState(() => pushNotif = v),
                ),
                const SizedBox(height: 4),
                ToggleRow(
                  label: "Email",
                  value: emailNotif,
                  onChanged: (v) => setState(() => emailNotif = v),
                ),
                const SizedBox(height: 8),
                LabeledField(
                  label: "Quiet Hours",
                  trailingText: quietHours,
                  onTap: () {
                    // TODO: choose quiet hours
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const _ParentSection(
            title: "About Me",
            child: _AboutMeBox(),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ParentSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _ParentSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ChildCardSmall extends StatelessWidget {
  final String name;
  final String age;

  const _ChildCardSmall({
    required this.name,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            age,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutMeBox extends StatelessWidget {
  const _AboutMeBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        "Anxious about seizures, needs clear instructions.",
        style: TextStyle(
          color: Colors.white70,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Helpers – eventueel delen met Settings‑pagina





