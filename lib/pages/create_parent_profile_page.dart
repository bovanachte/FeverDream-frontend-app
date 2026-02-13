import "package:flutter/material.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";
import "package:feverdream_frontend/home.dart";

class CreateParentProfilePage extends StatefulWidget {
  final String userEmail;
  final String userId;

  const CreateParentProfilePage({
    super.key,
    required this.userEmail,
    required this.userId,
  });

  @override
  State<CreateParentProfilePage> createState() =>
      _CreateParentProfilePageState();
}

class _CreateParentProfilePageState extends State<CreateParentProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _aboutMeController = TextEditingController();

  String preferredLanguage = "English";
  String temperatureUnit = "°C";
  bool summaryEmails = true;
  bool pushNotif = true;
  bool emailNotif = true;
  String quietHours = "22:00 - 07:00";
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _aboutMeController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    // For now, don't actually persist anything – just validate basic fields
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // In the future you can add Firestore write here using widget.userId

    if (!mounted) return;

    // Go to the already existing account / home page
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(key: HomeScreen.navigatorKey),
      ),
    );

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Complete Your Profile",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Profile header section (name, email, phone)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: c.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar placeholder
                              Center(
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFB8D4FF),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    "P",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText: "Full Name",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Please enter your name";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "Email: ${widget.userEmail}",
                                style: const TextStyle(
                                  color: Color(0xFFFF8EC3),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: "Phone Number (optional)",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Care Preferences
                        _ParentSection(
                          title: "Care Preferences",
                          child: Column(
                            children: [
                              DropdownRow(
                                label: "Preferred Language",
                                value: preferredLanguage,
                                onTap: () {
                                  // TODO: show language picker
                                },
                              ),
                              const SizedBox(height: 8),
                              DropdownRow(
                                label: "Temperature Unit",
                                value: temperatureUnit,
                                onTap: () {
                                  // TODO: show temperature unit picker
                                },
                              ),
                              const SizedBox(height: 8),
                              LabeledField(
                                label: "Emergency Contact",
                                trailingText: "Select Contact",
                                onTap: () {
                                  // TODO: select emergency contact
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

                        // Notifications
                        _ParentSection(
                          title: "Notifications",
                          child: Column(
                            children: [
                              ToggleRow(
                                label: "Push Notifications",
                                value: pushNotif,
                                onChanged: (v) =>
                                    setState(() => pushNotif = v),
                              ),
                              const SizedBox(height: 4),
                              ToggleRow(
                                label: "Email Notifications",
                                value: emailNotif,
                                onChanged: (v) =>
                                    setState(() => emailNotif = v),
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

                        // About Me
                        _ParentSection(
                          title: "About Me",
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextFormField(
                              controller: _aboutMeController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText:
                                    "Tell us about yourself and your care preferences...",
                                hintStyle: TextStyle(
                                  color: Colors.black38,
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Complete Profile button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: _isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : ElevatedButton(
                                  onPressed: _saveProfile,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: c.accentPink,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    "Complete Profile",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Lightweight copy of the section container from ParentProfilePage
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
