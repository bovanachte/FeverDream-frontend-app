import "dart:convert";

import "package:feverdream_frontend/config/api_config.dart";
import "package:feverdream_frontend/models/child.dart";
import "package:feverdream_frontend/models/parent_profile.dart";
import "package:feverdream_frontend/theme/temperature_unit_notifier.dart";
import "package:feverdream_frontend/widgets/about_me_box.dart";
import "package:feverdream_frontend/widgets/add_child_card.dart";
import "package:feverdream_frontend/widgets/child_card_small.dart";
import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/parent_section.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/pages/child_profile_page.dart";
import "package:feverdream_frontend/pages/add_child_profile_screen.dart";
import "package:feverdream_frontend/pages/settings_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:http/http.dart" as http;
import "package:shared_preferences/shared_preferences.dart";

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

  String? _name;
  String? _email;
  String? _phone;
  String? _emergencyContact;
  String? _aboutMe;

  bool _loading = true;
  String? _error;

  int? _parentId;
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
      final ok = await _fetchParentProfile(quiet: true);
      if (ok && _parentId != null) {
        await _fetchChildren(_parentId!);
      }
      if (ok && user != null) {
        await _fetchSettings(user.uid);
      }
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
      final parentLoaded = await _fetchParentProfile();
      if (parentLoaded && _parentId != null) {
        await _fetchChildren(_parentId!);
      }
      if (parentLoaded && user != null) {
        await _fetchSettings(user.uid);
      }
      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (e, st) {
      debugPrint("ParentProfilePage: _loadAll exception: $e\n$st");
      if (mounted) {
        setState(() {
          _error = "Could not load profile: $e";
          _loading = false;
        });
      }
    }
  }

  Future<bool> _fetchParentProfile({bool quiet = false}) async {
    debugPrint("ParentProfilePage: _fetchParentProfile start");
    final user = FirebaseAuth.instance.currentUser;
    debugPrint("ParentProfilePage: currentUser = $user");

    if (user == null) {
      setState(() {
        _error = "Not signed in";
        _loading = false;
      });
      return false;
    }

    final userId = user.uid;
    final uri = Uri.parse("$kBackendBaseUrl/parents/profile/$userId");
    debugPrint("ParentProfilePage: GET $uri");

    try {
      final response = await http.get(uri);
      debugPrint(
        "ParentProfilePage: status=${response.statusCode}, body=${response.body}",
      );

      if (response.statusCode == 200) {
        final dynamic raw = jsonDecode(response.body);
        if (raw is! Map<String, dynamic>) {
          if (!quiet) setState(() { _error = "Unexpected response format"; _loading = false; });
          return false;
        }

        final profile = ParentProfile.fromJson(raw);
        setState(() {
          _parentId = profile.id;
          _name = profile.name.isEmpty ? null : profile.name;
          _email = profile.userEmail.isEmpty ? null : profile.userEmail;
          _phone = profile.phone;
          _emergencyContact = profile.emergencyContact;
          _aboutMe = profile.aboutMe;
        });
        return true;
      } else if (response.statusCode == 404) {
        final creationTime = user.metadata.creationTime;
        final now = DateTime.now();
        final accountAge = now.difference(creationTime ?? now);

        if (accountAge.inSeconds > 30) {
          debugPrint(
              "ParentProfilePage: Profile not found (404) for existing user, signing out");
          await FirebaseAuth.instance.signOut();
          if (!quiet) setState(() { _error = "Profile not found. Signing out..."; _loading = false; });
        } else {
          debugPrint(
              "ParentProfilePage: Profile not found (404) but user is brand new, showing error");
          if (!quiet) setState(() { _error = "Profile not yet created. Please complete your profile."; _loading = false; });
        }
        return false;
      } else {
        if (!quiet) setState(() { _error = "Error ${response.statusCode}: ${response.reasonPhrase ?? 'Unknown error'}"; _loading = false; });
        return false;
      }
    } catch (e, st) {
      debugPrint("ParentProfilePage: exception: $e\n$st");
      if (!quiet) setState(() { _error = "Could not load profile: $e"; _loading = false; });
      return false;
    }
  }

  Future<void> _fetchSettings(String userId) async {
    final uri = Uri.parse("$kBackendBaseUrl/parents/settings/$userId");
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          preferredLanguage = data['preferred_language'] as String? ?? preferredLanguage;
          temperatureUnit = data['temperature_unit'] as String? ?? temperatureUnit;
          summaryEmails = data['summary_emails'] as bool? ?? summaryEmails;
          pushNotif = data['push_notifications'] as bool? ?? pushNotif;
          emailNotif = data['email_notifications'] as bool? ?? emailNotif;
          quietHours = data['quiet_hours'] as String? ?? quietHours;
        });
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('push_notifications', pushNotif);
        await prefs.setString('quiet_hours', quietHours);
      }
    } catch (e) {
      debugPrint("ParentProfilePage: _fetchSettings exception: $e");
    }
  }

  Future<void> _fetchChildren(int parentId) async {
    final uri = Uri.parse("$kBackendBaseUrl/children/parents/$parentId/children");
    debugPrint("ParentProfilePage: GET children $uri");

    try {
      final response = await http.get(uri);
      debugPrint(
          "ParentProfilePage: children status=${response.statusCode}");

      if (response.statusCode == 200) {
        final dynamic raw = jsonDecode(response.body);
        if (raw is List) {
          setState(() {
            _children = raw
                .whereType<Map<String, dynamic>>()
                .map(Child.fromJson)
                .toList();
          });
        }
      } else {
        debugPrint(
            "ParentProfilePage: failed to load children: ${response.statusCode}");
      }
    } catch (e, st) {
      debugPrint("ParentProfilePage: _fetchChildren exception: $e\n$st");
    }
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final uri = Uri.parse("$kBackendBaseUrl/parents/settings/${user.uid}");
      final response = await http.patch(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({key: value}),
      );
      if (response.statusCode != 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to save setting (${response.statusCode})"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("ParentProfilePage: _updateSetting exception: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _updatePreference(String key, dynamic value) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final userId = user.uid;
      final uri =
          Uri.parse("$kBackendBaseUrl/parents/profile/$userId");
      debugPrint("ParentProfilePage: PATCH $uri with {$key: $value}");

      final response = await http.patch(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({key: value}),
      );

      debugPrint(
        "ParentProfilePage: update status=${response.statusCode}, body=${response.body}",
      );

      if (response.statusCode == 200) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Preference saved'),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (context.mounted) {
          if (response.statusCode == 405) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Failed to save preferences: Method not implemented'),
                backgroundColor: Colors.red,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content:
                    Text("Failed to save preferences. Try again later."),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("ParentProfilePage: update exception: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving preference: $e'),
            backgroundColor: Colors.red,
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


  // method still needs to be implemented in backend, temporary method for now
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
                  "This will permanently remove $name and all associated data. This cannot be undone.",
                  style: TextStyle(color: c.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(
                      "Remove",
                      style: TextStyle(
                        color: Colors.white,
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
      final uri = Uri.parse("$kBackendBaseUrl/children/$childId");
      final resp = await http.delete(uri);
      if (!mounted) return;
      if (resp.statusCode == 200 || resp.statusCode == 204) {
        setState(() => _children.removeWhere((c) => c.id == childId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$name removed"), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to remove $name (${resp.statusCode})"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _showAboutMeDialog() async {
    final controller = TextEditingController(text: _aboutMe ?? "");
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("About Me"),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText:
                  "Tell us about yourself and your care preferences...",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text),
              child: const Text("Save"),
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
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFB8D4FF),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          (_name != null && _name!.isNotEmpty)
                              ? _name!
                                  .trim()
                                  .split(" ")
                                  .take(2)
                                  .map((e) => e[0])
                                  .join()
                                  .toUpperCase()
                              : "P",
                          style: const TextStyle(
                            color: Colors.black,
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
                            Text(
                              "Phone: ${_phone ?? 'Not set'}",
                              style: const TextStyle(
                                color: Color(0xFFFF8EC3),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Email: ${_email ?? 'Unknown'}",
                              style: const TextStyle(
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
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Error signing out: $e'),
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
                          String ageLabel = "Age: –";
                          if (dobStr != null) {
                            try {
                              final dob = DateTime.parse(dobStr);
                              final now = DateTime.now();
                              int years = now.year - dob.year;
                              final hasBirthday =
                                  (now.month > dob.month) ||
                                      (now.month == dob.month && now.day >= dob.day);
                              if (!hasBirthday) years--;
                              if (years < 0) years = 0;
                              ageLabel = "Age: $years";
                            } catch (_) {}
                          }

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





