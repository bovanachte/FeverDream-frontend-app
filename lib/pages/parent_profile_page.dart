import "dart:convert";

import "package:feverdream_frontend/config/api_config.dart";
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
  String? _aboutMe;

  bool _loading = true;
  String? _error;

  int? _parentId;
  List<Map<String, dynamic>> _children = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
      _children = [];
    });

    try {
      final parentLoaded = await _fetchParentProfile();
      if (parentLoaded && _parentId != null) {
        await _fetchChildren(_parentId!);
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

  Future<bool> _fetchParentProfile() async {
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
          setState(() {
            _error = "Unexpected response format";
            _loading = false;
          });
          return false;
        }

        final data = raw;
        setState(() {
          _parentId = data["id"] as int?;
          _name = data["name"] as String?;
          _email = data["user_email"] as String?;
          _phone = data["phone"] as String?;

          preferredLanguage =
              (data["preferred_language"] as String?) ?? preferredLanguage;
          temperatureUnit =
              (data["temperature_unit"] as String?) ?? temperatureUnit;
          summaryEmails =
              (data["summary_emails"] as bool?) ?? summaryEmails;
          pushNotif =
              (data["push_notifications"] as bool?) ?? pushNotif;

          SharedPreferences.getInstance().then((prefs) {
            prefs.setBool('push_notifications', pushNotif);
          });

          emailNotif =
              (data["email_notifications"] as bool?) ?? emailNotif;
          quietHours =
              (data["quiet_hours"] as String?) ?? quietHours;
          _aboutMe = data["about_me"] as String?;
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
          setState(() {
            _error = "Profile not found. Signing out...";
            _loading = false;
          });
        } else {
          debugPrint(
              "ParentProfilePage: Profile not found (404) but user is brand new, showing error");
          setState(() {
            _error =
                "Profile not yet created. Please complete your profile.";
            _loading = false;
          });
        }
        return false;
      } else {
        setState(() {
          _error =
              "Error ${response.statusCode}: ${response.reasonPhrase ?? 'Unknown error'}";
          _loading = false;
        });
        return false;
      }
    } catch (e, st) {
      debugPrint("ParentProfilePage: exception: $e\n$st");
      setState(() {
        _error = "Could not load profile: $e";
        _loading = false;
      });
      return false;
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
            _children =
                raw.whereType<Map<String, dynamic>>().toList();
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
      await _updatePreference("preferred_language", selected);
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
      await _updatePreference("temperature_unit", selected);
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
      await _updatePreference("quiet_hours", newQuietHours);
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
                  child: Row(
                    children: [
                      if (_children.isEmpty)
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              final userId = FirebaseAuth.instance.currentUser?.uid;
                              if (userId == null) return;
                              Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => AddChildProfileScreen(userId: userId),
 ),
    
                              );
                            },
                            child: const _AddChildCard(),
                          ),
                        )
                      else ...[
                        ..._children.take(3).map((child) {
                          final name =
                              child["name"] as String? ?? "Child";
                          final dobStr =
                              child["date_of_birth"] as String?;
                          String ageLabel = "Age: –";
                          if (dobStr != null) {
                            try {
                              final dob =
                                  DateTime.parse(dobStr);
                              final now = DateTime.now();
                              int years = now.year - dob.year;
                              final hasBirthday =
                                  (now.month > dob.month) ||
                                      (now.month ==
                                              dob.month &&
                                          now.day >=
                                              dob.day);
                              if (!hasBirthday) years--;
                              if (years < 0) years = 0;
                              ageLabel = "Age: $years";
                            } catch (_) {}
                          }

                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                final id =
                                    child["id"] as int?;
                                if (id == null) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChildProfilePage(
                                      childId: id,
                                    ),
                                  ),
                                );
                              },
                              child: _ChildCardSmall(
                                name: name,
                                age: ageLabel,
                              ),
                            ),
                          );
                        }).toList(),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              final userId = FirebaseAuth.instance.currentUser?.uid;
                              if (userId == null) return;
                              Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => AddChildProfileScreen(userId: userId),
 ),
    
                              );
                            },
                            child: const _AddChildCard(),
                          ),
                        ),
                      ],
                    ],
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
                        trailingText: "Contact Name",
                        onTap: () {
                          // TODO: choose contact
                        },
                      ),
                      const SizedBox(height: 8),
                      ToggleRow(
                        label: "Summary Emails",
                        value: summaryEmails,
                        onChanged: (v) async {
                          setState(() => summaryEmails = v);
                          await _updatePreference(
                            "summary_emails",
                            v,
                          );
                        },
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
                          final prefs =
                              await SharedPreferences
                                  .getInstance();
                          await prefs.setBool(
                              'push_notifications', v);
                          await _updatePreference(
                              "push_notifications", v);
                        },
                      ),
                      const SizedBox(height: 4),
                      ToggleRow(
                        label: "Email",
                        value: emailNotif,
                        onChanged: (v) async {
                          setState(() => emailNotif = v);
                          await _updatePreference(
                              "email_notifications", v);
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
                    child: _AboutMeBox(aboutMe: _aboutMe),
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
  final String? aboutMe;

  const _AboutMeBox({this.aboutMe});

  @override
  Widget build(BuildContext context) {
    final text = (aboutMe != null && aboutMe!.isNotEmpty)
        ? aboutMe!
        : "Tell us about yourself and your care preferences...";
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 13,
        ),
      ),
    );
  }
}
