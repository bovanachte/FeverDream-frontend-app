import "package:feverdream_frontend/api/child_api.dart";
import "package:feverdream_frontend/services/notification_service.dart";
import "package:feverdream_frontend/utils/profile_utils.dart";
import "package:feverdream_frontend/api/parent_api.dart";
import "package:feverdream_frontend/api/settings_api.dart";
import "package:feverdream_frontend/models/child/child.dart";
import "package:feverdream_frontend/theme/temperature_unit_notifier.dart";
import "package:feverdream_frontend/widgets/child/about_me_box.dart";
import "package:feverdream_frontend/widgets/child/add_child_card.dart";
import "package:feverdream_frontend/widgets/child/child_card_small.dart";
import "package:feverdream_frontend/widgets/common/dropdown_row.dart";
import "package:feverdream_frontend/widgets/common/labeled_field.dart";
import "package:feverdream_frontend/widgets/child/parent_section.dart";
import "package:feverdream_frontend/widgets/common/toggle_row.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/pages/child/child_profile_page.dart";
import "package:feverdream_frontend/pages/child/add_child_profile_screen.dart";
import "package:feverdream_frontend/pages/settings/settings_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:shared_preferences/shared_preferences.dart";

class ParentProfilePage extends StatefulWidget {
  const ParentProfilePage({super.key});

  @override
  State<ParentProfilePage> createState() => _ParentProfilePageState();
}

class _ParentProfilePageState extends State<ParentProfilePage> {
  String preferredLanguage = "English";
  String temperatureUnit = TemperatureUnitNotifier.instance.value;
  bool summaryEmails = true;
  bool pushNotif = true;
  bool emailNotif = true;
  String quietHours = "22:00 - 07:00";

  int? _parentId;
  String? _name;
  String? _email;
  String? _phone;
  String? _emergencyContact;
  String? _aboutMe;

  bool _loading = true;
  String? _error;


  List<Child> _children = [];
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final profile = await ParentApi().getProfile(user.uid);
      if (profile == null) return;
      final results = await Future.wait([
        ParentApi().getChildren(profile.id),
        SettingsApi().getSettings(user.uid),
      ]);
      final settings = results[1] as dynamic;
      if (mounted) {
        setState(() {
          _parentId = profile.id;
          _name = profile.name.isEmpty ? null : profile.name;
          _email = profile.userEmail.isEmpty ? null : profile.userEmail;
          _phone = profile.phone;
          _emergencyContact = profile.emergencyContact;
          _aboutMe = profile.aboutMe;
          _children = results[0] as List<Child>;
          quietHours = settings.quietHours ?? quietHours;
        });
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('quiet_hours', quietHours);
    } catch (e) {
      debugPrint("ParentProfilePage: refresh error $e");
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
      _children = [];
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() { _error = "Not signed in"; _loading = false; });
        return;
      }

      final profile = await ParentApi().getProfile(user.uid);
      if (profile == null) {
        final creationTime = user.metadata.creationTime;
        final accountAge = DateTime.now().difference(creationTime ?? DateTime.now());
        if (accountAge.inSeconds > 30) {
          NotificationService.cancelSubscriptions();
          await FirebaseAuth.instance.signOut();
          setState(() { _error = "Profile not found. Signing out..."; _loading = false; });
        } else {
          setState(() { _error = "Profile not yet created. Please complete your profile."; _loading = false; });
        }
        return;
      }

      setState(() {
        _parentId = profile.id;
        _name = profile.name.isEmpty ? null : profile.name;
        _email = profile.userEmail.isEmpty ? null : profile.userEmail;
        _phone = profile.phone;
        _emergencyContact = profile.emergencyContact;
        _aboutMe = profile.aboutMe;
      });

      final results = await Future.wait([
        ParentApi().getChildren(profile.id),
        SettingsApi().getSettings(user.uid),
      ]);
      final settings = results[1] as dynamic;
      setState(() {
        _children = results[0] as List<Child>;
        quietHours = settings.quietHours ?? quietHours;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('push_notifications', pushNotif);
      await prefs.setString('quiet_hours', quietHours);

    } catch (e, st) {
      debugPrint("ParentProfilePage: _loadAll exception: $e\n$st");
      if (mounted) setState(() => _error = "Could not load profile: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await SettingsApi().updateSettings(user.uid, {key: value});
    } catch (e) {
      debugPrint("ParentProfilePage: _updateSetting exception: $e");
      if (mounted) {
        final c = AppColors.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving: $e"), backgroundColor: c.errorRed),
        );
      }
    }
  }

  Future<void> _updatePreference(String key, dynamic value) async {
    try {
      if (_parentId == null) return;
      await ParentApi().updateProfileById(_parentId!, {key: value});
      if (mounted) {
        final c = AppColors.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Preference saved'),
            duration: const Duration(seconds: 1),
            backgroundColor: c.successGreen,
          ),
        );
      }
    } catch (e) {
      debugPrint("ParentProfilePage: update exception: $e");
      if (mounted) {
        final c = AppColors.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving preference: $e'),
            backgroundColor: c.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _showLanguageDialog() async {
    final languages = ["English", "Spanish", "French", "German", "Chinese"];
    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Select Language"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: languages.map((lang) {
              return ListTile(
                title: Text(lang),
                selected: lang == preferredLanguage,
                onTap: () => Navigator.of(context).pop(lang),
              );
            }).toList(),
          ),
        );
      },
    );

    if (selected != null && selected != preferredLanguage) {
      setState(() => preferredLanguage = selected);
      await _updateSetting("preferred_language", selected);
    }
  }

  Future<void> _showTemperatureUnitDialog() async {
    final units = ["°C", "°F"];
    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Select Temperature Unit"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: units.map((unit) {
              return ListTile(
                title: Text(unit),
                selected: unit == temperatureUnit,
                onTap: () => Navigator.of(context).pop(unit),
              );
            }).toList(),
          ),
        );
      },
    );

    if (selected != null && selected != temperatureUnit) {
      setState(() => temperatureUnit = selected);
      TemperatureUnitNotifier.instance.setUnit(selected);
      await _updateSetting("temperature_unit", selected);
    }
  }

  Future<void> _showQuietHoursDialog() async {
    TimeOfDay startTime = const TimeOfDay(hour: 22, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 7, minute: 0);

    final parts = quietHours.split(" - ");
    if (parts.length == 2) {
      final startParts = parts[0].split(":");
      final endParts = parts[1].split(":");
      if (startParts.length == 2 && endParts.length == 2) {
        startTime = TimeOfDay(
          hour: int.tryParse(startParts[0]) ?? 22,
          minute: int.tryParse(startParts[1]) ?? 0,
        );
        endTime = TimeOfDay(
          hour: int.tryParse(endParts[0]) ?? 7,
          minute: int.tryParse(endParts[1]) ?? 0,
        );
      }
    }

    final pickedStart = await showTimePicker(
      context: context,
      initialTime: startTime,
      helpText: "Select quiet hours START",
    );
    if (pickedStart == null || !context.mounted) return;

    final pickedEnd = await showTimePicker(
      context: context,
      initialTime: endTime,
      helpText: "Select quiet hours END",
    );
    if (pickedEnd == null || !context.mounted) return;

    String format(TimeOfDay t) =>
        "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

    final newQuietHours =
        "${format(pickedStart)} - ${format(pickedEnd)}";

    if (newQuietHours != quietHours) {
      setState(() => quietHours = newQuietHours);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('quiet_hours', newQuietHours);
      await _updateSetting("quiet_hours", newQuietHours);
    }
  }

  Future<void> _showPhoneDialog() async {
    final c = AppColors.of(context);
    final controller = TextEditingController(text: _phone ?? "");
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.dialogBackground,
        title: Text("Phone Number", style: TextStyle(color: c.textPrimary)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          style: TextStyle(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: "+1 234 567 8900",
            hintStyle: TextStyle(color: c.textTertiary),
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
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Cancel", style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text("Save", style: TextStyle(color: c.buttonBlue)),
          ),
        ],
      ),
    );

    if (result != null && result != _phone) {
      setState(() => _phone = result.isEmpty ? null : result);
      await _updatePreference("phone", result.isEmpty ? null : result);
    }
  }

  Future<void> _showEmergencyContactDialog() async {
    final c = AppColors.of(context);
    final controller = TextEditingController(text: _emergencyContact ?? "");
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.dialogBackground,
        title: Text("Emergency Contact", style: TextStyle(color: c.textPrimary)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: "Full name",
            hintStyle: TextStyle(color: c.textTertiary),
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
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Cancel", style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text("Save", style: TextStyle(color: c.buttonBlue)),
          ),
        ],
      ),
    );

    if (result != null && result != _emergencyContact) {
      setState(() => _emergencyContact = result.isEmpty ? null : result);
      await _updatePreference("emergency_contact", result.isEmpty ? null : result);
    }
  }

  Future<void> _removeChild(int childId, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final c = AppColors.of(context);
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: c.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Remove $name?",
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "This will unlink $name from your account. If no other parents are linked, the child will be deleted after 14 days.",
                  style: TextStyle(color: c.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.errorRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(
                      "Remove",
                      style: TextStyle(
                        color: c.onAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.alertBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      "Cancel",
                      style: TextStyle(
                        color: c.textPrimary,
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

    if (confirmed != true || !mounted) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Not authenticated');
      }

      final profile = await ParentApi().getProfile(user.uid);
      if (profile == null) {
        throw Exception('Parent profile not found');
      }

      final result = await ChildApi().unlinkChildFromParent(childId, profile.id);

      if (!mounted) return;

      setState(() => _children.removeWhere((c) => c.id == childId));

      final c = AppColors.of(context);
      final message = result['message'] ?? '$name removed';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: c.successGreen,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (mounted) {
        final c = AppColors.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: c.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _showAboutMeDialog() async {
    final c = AppColors.of(context);
    final controller = TextEditingController(text: _aboutMe ?? "");
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: c.dialogBackground,
          title: Text("About Me", style: TextStyle(color: c.textPrimary)),
          content: TextField(
            controller: controller,
            maxLines: 5,
            style: TextStyle(color: c.textPrimary),
            decoration: InputDecoration(
              hintText:
                  "Tell us about yourself and your care preferences...",
              hintStyle: TextStyle(color: c.textTertiary),
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancel", style: TextStyle(color: c.textSecondary)),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text),
              child: Text("Save", style: TextStyle(color: c.buttonBlue)),
            ),
          ],
        );
      },
    );

    if (result != null && result != _aboutMe) {
      setState(() => _aboutMe = result);
      await _updatePreference("about_me", result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (_loading) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _loadAll,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: _refreshing ? 2 : 0,
            child: LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation(c.buttonBlue),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header with avatar and profile info
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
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
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.avatarBackground,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          (_name != null && _name!.isNotEmpty)
                              ? initials(_name!)
                              : "P",
                          style: TextStyle(
                            color: c.onAccent,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              _name ?? "Parent",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Parent",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  "Phone: ${_phone ?? 'Not set'}",
                                  style: TextStyle(
                                    color: c.accentPink,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: _showPhoneDialog,
                                  child: Icon(
                                    Icons.edit,
                                    size: 12,
                                    color: c.accentPink,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Email: ${_email ?? 'Unknown'}",
                              style: TextStyle(
                                color: c.accentPink,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            NotificationService.cancelSubscriptions();
                            await FirebaseAuth.instance.signOut();
                          } catch (e) {
                            if (context.mounted) {
                              final c = AppColors.of(context);
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Error signing out: $e'),
                                  backgroundColor: c.errorRed,
                                ),
                              );
                            }
                          }
                        },
                        child: Text(
                          "Log Out",
                          style: TextStyle(
                            color: c.accentPink,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // My Children (dynamic)
                ParentSection(
                  title: "My Children",
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ..._children.expand((child) {
                          final name = child.name.isEmpty ? "Child" : child.name;
                          final dobStr = child.dateOfBirth;
                          final ageLabel = calculateAge(dobStr);

                          return [
                            SizedBox(
                              width: 100,
                              child: GestureDetector(
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ChildProfilePage(childId: child.id),
                                    ),
                                  );
                                  _refresh();
                                },
                                onLongPress: () => _removeChild(child.id, name),
                                child: ChildCardSmall(name: name, age: ageLabel),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ];
                        }),
                        SizedBox(
                          width: 100,
                          child: GestureDetector(
                            onTap: () async {
                              final userId = FirebaseAuth.instance.currentUser?.uid;
                              if (userId == null) return;
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddChildProfileScreen(userId: userId),
                                ),
                              );
                              _refresh();
                            },
                            child: const AddChildCard(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Care Preferences
                ParentSection(
                  title: "Care Preferences",
                  child: Column(
                    children: [
                      DropdownRow(
                        label: "Preferred Language",
                        value: preferredLanguage,
                        onTap: _showLanguageDialog,
                      ),
                      const SizedBox(height: 8),
                      DropdownRow(
                        label: "Temperature Unit",
                        value: temperatureUnit,
                        onTap: _showTemperatureUnitDialog,
                      ),
                      const SizedBox(height: 8),
                      LabeledField(
                        label: "Emergency Contact",
                        trailingText: _emergencyContact ?? "Not set",
                        onTap: _showEmergencyContactDialog,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Notifications
                ParentSection(
                  title: "Notifications for Me",
                  child: Column(
                    children: [
                      ToggleRow(
                        label: "Push",
                        value: pushNotif,
                        onChanged: (v) async {
                          setState(() => pushNotif = v);
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('push_notifications', v);
                          await _updateSetting("push_notifications", v);
                        },
                      ),
                      const SizedBox(height: 8),
                      LabeledField(
                        label: "Quiet Hours",
                        trailingText: quietHours,
                        onTap: _showQuietHoursDialog,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                ParentSection(
                  title: "About Me",
                  child: GestureDetector(
                    onTap: _showAboutMeDialog,
                    child: AboutMeBox(aboutMe: _aboutMe),
                  ),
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
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsPage(),
                        ),
                      );
                    },
                    icon: Icon(Icons.settings,
                        color: c.textPrimary),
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