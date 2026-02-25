import "dart:convert";

import "package:feverdream_frontend/theme/app_colors.dart";
import "package:feverdream_frontend/theme/font_size_notifier.dart";
import "package:feverdream_frontend/theme/theme_notifier.dart";
import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/settings_section.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";
import "package:feverdream_frontend/widgets/two_column_text_row.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/config/api_config.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:http/http.dart" as http;

/// SETTINGS PAGE  (via settings icoontje Home)

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom‑nav‑item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  HomeScreen.navigateToTab(index);
  // Replace the entire stack with HomeScreen (no animation, feels like a tab switch)
  Navigator.of(context).pushAndRemoveUntil(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) =>
          HomeScreen(key: HomeScreen.navigatorKey),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
    (_) => false,
  );
}

class SettingsPage extends StatefulWidget {
  final int previousTabIndex;

  const SettingsPage({super.key, this.previousTabIndex = 3});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Values mirrored from backend
  double attentionTemp = 37.5;
  double feverTemp = 38.0;
  double highFeverTemp = 38.5;
  double lowTemp = 35.0;

  bool rapidRiseAlert = true;
  bool rapidDropAlert = false;

  String repeatAlerts = "Never";
  String quietHours = "Set quiet hours (e.g. 22:00 - 07:00)";

  String dataStorage = "1 week";
  bool backupToCloud = true;

  bool useAiDetection = true;
  bool useDataAnonymously = true;

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override

  Future<String?> _currentUserId() async {
    final user = FirebaseAuth.instance.currentUser;
    return user?.uid;
  }

  Future<void> _loadSettings() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final userId = await _currentUserId();
      if (userId == null) {
        setState(() {
          _error = "Not signed in";
          _loading = false;
        });
        return;
      }

      final uri =
          Uri.parse("$kBackendBaseUrl/parents/settings/$userId");
      final resp = await http.get(uri);

      if (resp.statusCode == 200) {
        final raw = jsonDecode(resp.body);
        if (raw is! Map<String, dynamic>) {
          setState(() {
            _error = "Unexpected settings format";
            _loading = false;
          });
          return;
        }

        final data = raw;
        setState(() {
          attentionTemp =
              (data["attention_temp"] as num?)?.toDouble() ??
                  attentionTemp;
          feverTemp =
              (data["fever_temp"] as num?)?.toDouble() ?? feverTemp;
          highFeverTemp =
              (data["high_fever_temp"] as num?)?.toDouble() ??
                  highFeverTemp;
          lowTemp =
              (data["low_temp"] as num?)?.toDouble() ?? lowTemp;

          rapidRiseAlert =
              (data["rapid_rise_alert"] as bool?) ?? rapidRiseAlert;
          rapidDropAlert =
              (data["rapid_drop_alert"] as bool?) ?? rapidDropAlert;

          repeatAlerts =
              (data["repeat_alerts"] as String?) ?? repeatAlerts;
          quietHours =
              (data["quiet_hours"] as String?) ?? quietHours;

          dataStorage =
              (data["data_storage"] as String?) ?? dataStorage;
          backupToCloud =
              (data["backup_to_cloud"] as bool?) ?? backupToCloud;

          useAiDetection =
              (data["use_ai_detection"] as bool?) ?? useAiDetection;
          useDataAnonymously =
              (data["use_data_anonymously"] as bool?) ??
                  useDataAnonymously;
          _loading = false;
        });
      } else if (resp.statusCode == 404) {
        // No settings yet – keep defaults
        setState(() {
          _loading = false;
        });
      } else {
        setState(() {
          _error =
              "Error ${resp.statusCode}: ${resp.reasonPhrase ?? 'Unknown error'}";
          _loading = false;
        });
      }
    } catch (e, st) {
      debugPrint("SettingsPage: load error $e\n$st");
      setState(() {
        _error = "Could not load settings: $e";
        _loading = false;
      });
    }
  }

  Future<void> _patchSetting(Map<String, dynamic> patch) async {
    try {
      final userId = await _currentUserId();
      if (userId == null) return;

      final uri =
          Uri.parse("$kBackendBaseUrl/parents/settings/$userId");
      final resp = await http.patch(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(patch),
      );

      if (resp.statusCode != 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Failed to save setting (${resp.statusCode})"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving setting: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteAccount() async {
    final c = AppColors.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.dialogBackground,
        title: Text(
          "Delete account?",
          style: TextStyle(color: c.textPrimary),
        ),
        content: Text(
          "This will permanently delete your account and all associated data. This action cannot be undone.",
          style: TextStyle(color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel", style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.pinkAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // TODO: enable when backend endpoint is ready
      // final uri = Uri.parse("$kBackendBaseUrl/parents/profile/${user.uid}");
      // await http.delete(uri);

      await user.delete();
      // authStateChanges() stream in main.dart will navigate to LoginPage
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // dismiss loading
      if (e.code == "requires-recent-login") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Please sign out, sign back in, and try again.",
            ),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to delete account: ${e.message}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // dismiss loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error deleting account: $e"),
          backgroundColor: Colors.red,
        ),
      );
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
    String? backendField,
  }) async {
    // Parse "HH:mm - HH:mm"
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

    final value = "${_formatTime(start)} - ${_formatTime(end)}";
    onSave(value);
    if (backendField != null) {
      _patchSetting({backendField: value});
    }
  }

  // Show temperature input dialog
  Future<void> _showTemperatureDialog(
    String title,
    double currentValue,
    void Function(double) onSaveLocal,
    String backendField,
  ) async {
    final c = AppColors.of(context);
    final controller =
        TextEditingController(text: currentValue.toStringAsFixed(1));

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.dialogBackground,
        title: Text(
          title,
          style: TextStyle(color: c.textPrimary),
        ),
        content: TextField(
          controller: controller,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(color: c.textPrimary),
          decoration: InputDecoration(
            suffixText: "°C",
            suffixStyle: TextStyle(color: c.textSecondary),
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
            child: Text(
              "Cancel",
              style: TextStyle(color: c.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null) {
                onSaveLocal(value);
                _patchSetting({backendField: value});
                Navigator.pop(context);
              }
            },
            child: Text(
              "Save",
              style: TextStyle(color: c.buttonBlue),
            ),
          ),
        ],
      ),
    );
  }

  // Show dropdown selection dialog
  Future<void> _showDropdownDialog(
    String title,
    String currentValue,
    List<String> options,
    void Function(String) onSaveLocal,
    String backendField,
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
                onSaveLocal(option);
                _patchSetting({backendField: option});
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
    final themeNotifier = ThemeNotifier.instance;
    final fontSizeNotifier = FontSizeNotifier.instance;

    if (_loading) {
      return AppScaffoldWithNav(
        selectedIndex: widget.previousTabIndex,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: const SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null) {
      return AppScaffoldWithNav(
        selectedIndex: widget.previousTabIndex,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loadSettings,
                  child: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppScaffoldWithNav(
      selectedIndex: widget.previousTabIndex,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () =>
                        _openRootHome(context, index: widget.previousTabIndex),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Settings",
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
                  SettingsSection(
                    title: "Alerts & thresholds",
                    child: Column(
                      children: [
                        LabeledField(
                          label:
                              "Attention: rising and above ${attentionTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${attentionTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "Attention Temperature",
                              attentionTemp,
                              (value) => setState(
                                  () => attentionTemp = value),
                              "attention_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label:
                              "Fever: above ${feverTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${feverTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "Fever Temperature",
                              feverTemp,
                              (value) =>
                                  setState(() => feverTemp = value),
                              "fever_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label:
                              "High fever: above ${highFeverTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${highFeverTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "High Fever Temperature",
                              highFeverTemp,
                              (value) => setState(
                                  () => highFeverTemp = value),
                              "high_fever_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label:
                              "Low temperature: below ${lowTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${lowTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "Low Temperature",
                              lowTemp,
                              (value) => setState(() => lowTemp = value),
                              "low_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        ToggleRow(
                          label: "Rapid rise alert",
                          value: rapidRiseAlert,
                          onChanged: (v) {
                            setState(() => rapidRiseAlert = v);
                            _patchSetting({"rapid_rise_alert": v});
                          },
                        ),
                        const SizedBox(height: 4),
                        ToggleRow(
                          label: "Rapid drop alert",
                          value: rapidDropAlert,
                          onChanged: (v) {
                            setState(() => rapidDropAlert = v);
                            _patchSetting({"rapid_drop_alert": v});
                          },
                        ),
                        const SizedBox(height: 8),
                        DropdownRow(
                          label: "Repeat alerts while abnormal",
                          value: repeatAlerts,
                          onTap: () {
                            _showDropdownDialog(
                              "Repeat Alerts",
                              repeatAlerts,
                              [
                                "Never",
                                "Every 5 minutes",
                                "Every 15 minutes",
                                "Every 30 minutes",
                                "Every hour"
                              ],
                              (value) =>
                                  setState(() => repeatAlerts = value),
                              "repeat_alerts",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label: "Quiet hours",
                          trailingText: quietHours,
                          onTap: () {
                            _showQuietHoursPicker(
                              currentValue: quietHours,
                              onSave: (value) =>
                                  setState(() => quietHours = value),
                              backendField: "quiet_hours",
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SettingsSection(
                    title: "Sensors & data",
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TwoColumnTextRow(
                          left: "Sensor 1: Online",
                          right: "Battery: 80%",
                        ),
                        const SizedBox(height: 4),
                        const TwoColumnTextRow(
                          left: "Sensor 2:",
                          right: "Battery: N/A",
                        ),
                        const SizedBox(height: 4),
                        const TwoColumnTextRow(
                          left: "Sensor 3: Online",
                          right: "Battery: 65%",
                        ),
                        const SizedBox(height: 12),
                        DropdownRow(
                          label: "Data storage",
                          value: dataStorage,
                          onTap: () {
                            _showDropdownDialog(
                              "Data Storage",
                              dataStorage,
                              [
                                "1 week",
                                "2 weeks",
                                "1 month",
                                "3 months",
                                "6 months",
                                "1 year"
                              ],
                              (value) =>
                                  setState(() => dataStorage = value),
                              "data_storage",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        ToggleRow(
                          label: "Backup to secure cloud",
                          value: backupToCloud,
                          onChanged: (v) {
                            setState(() => backupToCloud = v);
                            _patchSetting({"backup_to_cloud": v});
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SettingsSection(
                    title: "Appearance",
                    child: Column(
                      children: [
                        ToggleRow(
                          label: "Dark mode",
                          value: !themeNotifier.isSystem &&
                              themeNotifier.isDark,
                          onChanged: (v) {
                            setState(() {
                              if (v) {
                                themeNotifier.setDark();
                              } else {
                                themeNotifier.setLight();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 4),
                        ToggleRow(
                          label: "Follow system theme",
                          value: themeNotifier.isSystem,
                          onChanged: (v) {
                            setState(() {
                              if (v) {
                                themeNotifier.setSystem();
                              } else {
                                themeNotifier.setDark();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        DropdownRow(
                          label: "Font size",
                          value: fontSizeNotifier.label,
                          onTap: () {
                            _showDropdownDialog(
                              "Font Size",
                              fontSizeNotifier.label,
                              ["Small", "Medium", "Large"],
                              (value) {
                                fontSizeNotifier.setByLabel(value);
                                setState(() {});
                              },
                              "font_size", // if you want to persist this too
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SettingsSection(
                    title: "AI & privacy",
                    child: Column(
                      children: [
                        ToggleRow(
                          label: "Use AI for pattern detection",
                          value: useAiDetection,
                          onChanged: (v) {
                            setState(() => useAiDetection = v);
                            _patchSetting({"use_ai_detection": v});
                          },
                        ),
                        const SizedBox(height: 4),
                        ToggleRow(
                          label: "Use my data anonymously",
                          value: useDataAnonymously,
                          onChanged: (v) {
                            setState(() => useDataAnonymously = v);
                            _patchSetting({"use_data_anonymously": v});
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Your data helps improve the app, but your personal info is never shared.",
                          style: TextStyle(
                            color: c.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Footer links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {
                          // TODO: open terms
                        },
                        child: Text(
                          "Terms",
                          style: TextStyle(
                            color: c.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // TODO: open privacy
                        },
                        child: Text(
                          "Privacy policy",
                          style: TextStyle(
                            color: c.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _deleteAccount,
                        child: const Text(
                          "Delete my account",
                          style: TextStyle(
                            color: Colors.pinkAccent,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



