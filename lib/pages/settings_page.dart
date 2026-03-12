import "dart:convert";

import "package:feverdream_frontend/models/parent_settings.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:feverdream_frontend/theme/color_palette.dart";
import "package:feverdream_frontend/theme/color_palette_notifier.dart";
import "package:feverdream_frontend/theme/font_size_notifier.dart";
import "package:feverdream_frontend/theme/theme_notifier.dart";
import "package:feverdream_frontend/widgets/dropdown_row.dart";
import "package:feverdream_frontend/widgets/labeled_field.dart";
import "package:feverdream_frontend/widgets/settings_section.dart";
import "package:feverdream_frontend/widgets/toggle_row.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/config/api_config.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:http/http.dart" as http;

void _openRootHome(BuildContext context, {int index = 0}) {
  HomeScreen.navigateToTab(index);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class SettingsPage extends StatefulWidget {
  final int previousTabIndex;

  const SettingsPage({super.key, this.previousTabIndex = 3});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  ParentSettings _settings = const ParentSettings();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<String?> _currentUserId() async {
    final user = FirebaseAuth.instance.currentUser;
    return user?.uid;
  }

  Future<void> _loadSettings() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    // Check if user is signed in
    try {
      final userId = await _currentUserId();
      if (userId == null) {
        setState(() {
          _error = "Not signed in";
          _loading = false;
        });
        return;
      }
      // Get settings specific to the logged-in parent
      final uri =
          Uri.parse("$kBackendBaseUrl/parents/settings/$userId");
      final resp = await http.get(uri);
      // Success state
      if (resp.statusCode == 200) {
        final raw = jsonDecode(resp.body);
        if (raw is! Map<String, dynamic>) {
          setState(() {
            _error = "Unexpected settings format";
            _loading = false;
          });
          return;
        }
        setState(() {
          _settings = ParentSettings.fromJson(raw);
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

  Future<bool> _patchSetting(Map<String, dynamic> patch) async {
    try {
      final userId = await _currentUserId();
      if (userId == null) return false;

      final uri =
          Uri.parse("$kBackendBaseUrl/parents/settings/$userId");
      final resp = await http.patch(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(patch),
      );

      if (resp.statusCode != 200) {
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Failed to save setting (${resp.statusCode})"),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving setting: $e"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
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

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Step 1: fetch the parent profile to get the integer parent_id
    final profileUri = Uri.parse("$kBackendBaseUrl/parents/profile/${user.uid}");
    final profileResp = await http.get(profileUri);

    if (profileResp.statusCode != 200) {
      if (!mounted) return;
      Navigator.of(context).pop(); // dismiss loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Could not find your profile (${profileResp.statusCode})"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final profileData = jsonDecode(profileResp.body) as Map<String, dynamic>;
    final parentId = profileData["id"] as int;

    // Step 2: delete the backend parent profile (handles child unlinking logic)
    final deleteUri = Uri.parse("$kBackendBaseUrl/parents/$parentId");
    final deleteResp = await http.delete(deleteUri);

    if (deleteResp.statusCode != 200) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to delete profile (${deleteResp.statusCode})"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Step 3: delete the Firebase account
    await user.delete();
    // authStateChanges() in main.dart navigates to LoginPage automatically

  } on FirebaseAuthException catch (e) {
    if (!mounted) return;
    Navigator.of(context).pop();
    if (e.code == "requires-recent-login") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please sign out, sign back in, and try again."),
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
    Navigator.of(context).pop();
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
                              "Attention: rising and above ${_settings.attentionTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${_settings.attentionTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "Attention Temperature",
                              _settings.attentionTemp,
                              (value) => setState(() => _settings = _settings.copyWith(attentionTemp: value)),
                              "attention_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label:
                              "Fever: above ${_settings.feverTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${_settings.feverTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "Fever Temperature",
                              _settings.feverTemp,
                              (value) => setState(() => _settings = _settings.copyWith(feverTemp: value)),
                              "fever_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label:
                              "High fever: above ${_settings.highFeverTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${_settings.highFeverTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "High Fever Temperature",
                              _settings.highFeverTemp,
                              (value) => setState(() => _settings = _settings.copyWith(highFeverTemp: value)),
                              "high_fever_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label:
                              "Low temperature: below ${_settings.lowTemp.toStringAsFixed(1)} °C",
                          trailingText:
                              "${_settings.lowTemp.toStringAsFixed(1)} °C",
                          onTap: () {
                            _showTemperatureDialog(
                              "Low Temperature",
                              _settings.lowTemp,
                              (value) => setState(() => _settings = _settings.copyWith(lowTemp: value)),
                              "low_temp",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        ToggleRow(
                          label: "Rapid rise alert",
                          value: _settings.rapidRiseAlert,
                          onChanged: (v) {
                            final old = _settings.rapidRiseAlert;
                            setState(() => _settings = _settings.copyWith(rapidRiseAlert: v));
                            _patchSetting({"rapid_rise_alert": v}).then((ok) {
                              if (!ok && mounted) setState(() => _settings = _settings.copyWith(rapidRiseAlert: old));
                            });
                          },
                        ),
                        const SizedBox(height: 4),
                        ToggleRow(
                          label: "Rapid drop alert",
                          value: _settings.rapidDropAlert,
                          onChanged: (v) {
                            final old = _settings.rapidDropAlert;
                            setState(() => _settings = _settings.copyWith(rapidDropAlert: v));
                            _patchSetting({"rapid_drop_alert": v}).then((ok) {
                              if (!ok && mounted) setState(() => _settings = _settings.copyWith(rapidDropAlert: old));
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        DropdownRow(
                          label: "Repeat alerts while abnormal",
                          value: _settings.repeatAlerts,
                          onTap: () {
                            _showDropdownDialog(
                              "Repeat Alerts",
                              _settings.repeatAlerts,
                              [
                                "Never",
                                "Every 5 minutes",
                                "Every 15 minutes",
                                "Every 30 minutes",
                                "Every hour"
                              ],
                              (value) => setState(() => _settings = _settings.copyWith(repeatAlerts: value)),
                              "repeat_alerts",
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        LabeledField(
                          label: "Quiet hours",
                          trailingText: _settings.quietHours,
                          onTap: () {
                            _showQuietHoursPicker(
                              currentValue: _settings.quietHours,
                              onSave: (value) => setState(() => _settings = _settings.copyWith(quietHours: value)),
                              backendField: "quiet_hours",
                            );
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
                          value: themeNotifier.isDark,
                          onChanged: themeNotifier.isSystem
                              ? null
                              : (v) {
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
                              "font_size",
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Colour theme",
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ValueListenableBuilder<ColorPalette>(
                          valueListenable: ColorPaletteNotifier.instance,
                          builder: (context, selected, _) {
                            return Row(
                              children: ColorPalette.values.map((palette) {
                                final isSelected = palette == selected;
                                return GestureDetector(
                                  onTap: () => ColorPaletteNotifier.instance.setPalette(palette),
                                  child: Tooltip(
                                    message: palette.label,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      margin: const EdgeInsets.only(right: 10),
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: palette.swatch,
                                        shape: BoxShape.circle,
                                        border: isSelected
                                            ? Border.all(color: c.textPrimary, width: 2.5)
                                            : Border.all(color: Colors.transparent, width: 2.5),
                                        boxShadow: isSelected
                                            ? [BoxShadow(color: palette.swatch.withValues(alpha: 0.5), blurRadius: 6, spreadRadius: 1)]
                                            : null,
                                      ),
                                      child: isSelected
                                          ? Icon(Icons.check, size: 16, color: Colors.white.withValues(alpha: 0.9))
                                          : null,
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Footer links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [  
                      TextButton(
                        onPressed: _deleteAccount,
                        child: const Text(
                          "Delete my account",
                          style: TextStyle(
                            color: Colors.pinkAccent,
                            fontSize: 14,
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



