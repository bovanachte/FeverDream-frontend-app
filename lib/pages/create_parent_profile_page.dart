import "dart:convert";

import "package:feverdream_frontend/config/api_config.dart";
import "package:feverdream_frontend/models/parent_profile.dart";
import "package:feverdream_frontend/theme/temperature_unit_notifier.dart";
import "package:feverdream_frontend/services/notification_service.dart";
import "package:feverdream_frontend/pages/onboarding_page.dart";
import "package:flutter/material.dart";
import "package:http/http.dart" as http;
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";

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
  final _emergencyContactController = TextEditingController();
  final _aboutMeController = TextEditingController();

  String preferredLanguage = "English";
  String temperatureUnit = "°C";
  bool summaryEmails = true;
  bool pushNotif = true;
  bool emailNotif = true;
  String quietHours = "22:00 - 07:00";

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadExistingProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emergencyContactController.dispose();
    _aboutMeController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingProfile() async {
    try {
      final uri =
          Uri.parse("$kBackendBaseUrl/parents/profile/${widget.userId}");
      final response = await http.get(uri);
      debugPrint("CreateParentProfilePage status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final profile = ParentProfile.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
        setState(() {
          _nameController.text = profile.name;
          _phoneController.text = profile.phone ?? "";
          _emergencyContactController.text = profile.emergencyContact ?? "";
          preferredLanguage = profile.preferredLanguage;
          temperatureUnit = profile.temperatureUnit;
          summaryEmails = profile.summaryEmails;
          pushNotif = profile.pushNotifications;
          emailNotif = profile.emailNotifications;
          quietHours = profile.quietHours;
          _aboutMeController.text = profile.aboutMe ?? "";
        });
      }
      // 404 = geen profiel; negeren en leeg formulier tonen
    } catch (_) {
      // Optional: logging/snackbar
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final emergencyContact = _emergencyContactController.text.trim();
    final about = _aboutMeController.text.trim();

    final body = jsonEncode({
      "user_id": widget.userId,
      "user_email": widget.userEmail,
      "name": name,
      "phone": phone.isEmpty ? null : phone,
      "emergency_contact": emergencyContact.isEmpty ? null : emergencyContact,
      "preferred_language": preferredLanguage,
      "temperature_unit": temperatureUnit,
      "summary_emails": summaryEmails,
      "push_notifications": pushNotif,
      "email_notifications": emailNotif,
      "quiet_hours": quietHours,
      "about_me": about.isEmpty ? null : about,
    });

    try {
      final uri = Uri.parse("$kBackendBaseUrl/parents/");
      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
        },
        body: body,
      );

      if (!mounted) return;

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Profile now exists — retry FCM token registration which failed
        // earlier because the profile row didn't exist yet at login time.
        await NotificationService.uploadFcmToken();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => OnboardingPage(userId: widget.userId),
          ),
          (route) => false,
        );
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _showError(
          data["detail"]?.toString() ?? "Profile already exists",
        );
      } else {
        _showError(
          "Error ${response.statusCode}: "
          "${response.reasonPhrase ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showError("Could not reach server: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  TimeOfDay _parseTime(String s) {
    final parts = s.split(":");
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  String _formatTime(TimeOfDay t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  Future<void> _showQuietHoursPicker({
    required String currentValue,
    required void Function(String) onSave,
  }) async {
    final parts = currentValue.split(" - ");
    final startInitial =
        parts.length == 2 ? _parseTime(parts[0]) : const TimeOfDay(hour: 22, minute: 0);
    final endInitial =
        parts.length == 2 ? _parseTime(parts[1]) : const TimeOfDay(hour: 7, minute: 0);

    final start = await showTimePicker(
      context: context,
      initialTime: startInitial,
      helpText: "Quiet hours start",
    );
    if (start == null || !mounted) return;

    final end = await showTimePicker(
      context: context,
      initialTime: endInitial,
      helpText: "Quiet hours end",
    );
    if (end == null || !mounted) return;

    onSave("${_formatTime(start)} - ${_formatTime(end)}");
  }

  Future<void> _showTextInputDialog({
    required String title,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    VoidCallback? onSaved,
  }) async {
    final c = AppColors.of(context);
    final tempController = TextEditingController(text: controller.text);

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.dialogBackground,
        title: Text(
          title,
          style: TextStyle(color: c.textPrimary),
        ),
        content: TextField(
          controller: tempController,
          keyboardType: keyboardType,
          style: TextStyle(color: c.textPrimary),
          decoration: InputDecoration(
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: c.textTertiary),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: c.buttonBlue),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              controller.text = tempController.text;
              onSaved?.call();
              Navigator.pop(context);
            },
            child: Text("Save", style: TextStyle(color: c.buttonBlue)),
          ),
        ],
      ),
    );
  }

  Future<void> _showDropdownDialog(
    String title,
    String currentValue,
    List<String> options,
    void Function(String) onSelected,
  ) async {
    final c = AppColors.of(context);

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.dialogBackground,
        title: Text(
          title,
          style: TextStyle(color: c.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            final isSelected = option == currentValue;
            return ListTile(
              title: Text(
                option,
                style: TextStyle(
                  color: isSelected ? c.buttonBlue : c.textPrimary,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isSelected
                  ? Icon(Icons.check, color: c.buttonBlue)
                  : null,
              onTap: () {
                onSelected(option);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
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
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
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
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: c.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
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
                                    borderRadius:
                                        BorderRadius.circular(12),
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
                                  labelText:
                                      "Phone Number (optional)",
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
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
                                  _showDropdownDialog(
                                    "Preferred Language",
                                    preferredLanguage,
                                    [
                                      "English",
                                      "Spanish",
                                      "French",
                                      "German",
                                      "Dutch",
                                      "Portuguese",
                                    ],
                                    (value) => setState(
                                        () => preferredLanguage = value),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              DropdownRow(
                                label: "Temperature Unit",
                                value: temperatureUnit,
                                onTap: () {
                                  _showDropdownDialog(
                                    "Temperature Unit",
                                    temperatureUnit,
                                    ["°C", "°F"],
                                    (value) => setState(() {
                                        temperatureUnit = value;
                                        TemperatureUnitNotifier.instance.setUnit(value);
                                      }),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              LabeledField(
                                label: "Emergency Contact",
                                trailingText:
                                    _emergencyContactController.text.isEmpty
                                        ? "Add number"
                                        : _emergencyContactController.text,
                                onTap: () {
                                  _showTextInputDialog(
                                    title: "Emergency Contact",
                                    controller: _emergencyContactController,
                                    keyboardType: TextInputType.phone,
                                    onSaved: () => setState(() {}),
                                  );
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
                                  _showQuietHoursPicker(
                                    currentValue: quietHours,
                                    onSave: (value) =>
                                        setState(() => quietHours = value),
                                  );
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
                                      borderRadius:
                                          BorderRadius.circular(28),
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
