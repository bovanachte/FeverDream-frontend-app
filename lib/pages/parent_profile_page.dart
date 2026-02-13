import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/pages/child_profile_page.dart";
import "package:feverdream_frontend/pages/add_child_profile_screen.dart";
import "package:feverdream_frontend/pages/settings_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:firebase_auth/firebase_auth.dart";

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

  _fetchParentProfile() {

  }

  _fetchParentChildren() {

  }

  _fetchCarePreferences() {

  }

  _fetchNotificationSettings() {

  }

  _fetchAboutMe() {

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
                Icon(Icons.person, color: c.textPrimary),
                const SizedBox(width: 8),
                Text(
                  "Parent Profile",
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
                // Header met avatar
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: c.cardBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFB8D4FF),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "EJ",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Erika Johnson",
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Mother",
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Phone: (123) 456-7890",
                        style: TextStyle(
                          color: Color(0xFFFF8EC3),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        "Email: erika.j@example.com",
                        style: TextStyle(
                          color: Color(0xFFFF8EC3),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      await FirebaseAuth.instance.signOut();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error signing out: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text(
                    "Log Out",
                    style: TextStyle(
                      color: Color(0xFFFF8EC3),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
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
                      age: "Age: 4",
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _ChildCardSmall(name: "Sophia", age: "Age: 7"),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _ChildCardSmall(name: "Oliver", age: "Age: 7"),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddChildProfileScreen(),
                        ),
                      );
                    },
                    child: const _AddChildCard(),
                  ),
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

          // Settings Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: c.textTertiary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SettingsPage(),
                  ),
                );
              },
              icon: Icon(Icons.settings, color: c.textPrimary),
              label: Text(
                "Settings",
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
              ],
            ),
          ),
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
    final c = AppColors.of(context);
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: c.textPrimary,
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
    final c = AppColors.of(context);
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: c.inputFieldBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            age,
            style: const TextStyle(
              color: Color(0xFFFF8EC3),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddChildCard extends StatelessWidget {
  const _AddChildCard();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: c.inputFieldBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add,
            color: c.textPrimary,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            "Add\nChild",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textPrimary,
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const TextField(
        maxLines: 4,
        decoration: InputDecoration(
          hintText: "Anxious about seizures, needs clear instructions",
          hintStyle: TextStyle(
            color: Colors.black38,
            fontSize: 13,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        style: TextStyle(
          color: Colors.black,
          fontSize: 13,
        ),
      ),
    );
  }
}

/// Helpers – eventueel delen met Settings-pagina
