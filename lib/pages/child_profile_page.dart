import 'dart:convert';

import "package:feverdream_frontend/models/child.dart";
import "package:feverdream_frontend/models/child_event.dart";
import "package:feverdream_frontend/models/fever_profile.dart";
import "package:feverdream_frontend/models/last_week_fever.dart";
import "package:feverdream_frontend/models/sensor.dart";
import "package:feverdream_frontend/widgets/account_circle.dart";
import "package:feverdream_frontend/widgets/child_section.dart";
import "package:feverdream_frontend/widgets/child_tag.dart";
import "package:feverdream_frontend/widgets/fever_profile_item.dart";
import "package:feverdream_frontend/pages/scan_sensor_screen.dart";
import "package:feverdream_frontend/pages/sensor_details_page.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:feverdream_frontend/utils/child_pdf_report.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:http/http.dart' as http;

void _openRootHome(BuildContext context, {int index = 0}) {
  HomeScreen.navigateToTab(index);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class ChildProfilePage extends StatefulWidget {
  final int childId;

  const ChildProfilePage({
    super.key,
    required this.childId,
  });

  @override
  State<ChildProfilePage> createState() => _ChildProfilePageState();
}

class _ChildProfilePageState extends State<ChildProfilePage> {
  bool _loading = true;
  String? _error;

  Child? _child;
  List<ChildEvent> _events = [];
  List<Sensor> _sensors = [];
  FeverProfile? _feverProfile;
  LastWeekFever? _lastWeekFever;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await Future.wait([
        _fetchChild(),
        _fetchEvents(),
        _fetchSensors(),
        _fetchFeverProfile(),
        _fetchLastWeekFever(),
      ]);
      setState(() {
        _loading = false;
      });
    } catch (e, st) {
      debugPrint("ChildProfilePage: exception $e\n$st");
      setState(() {
        _error = "Failed to load child profile: $e";
        _loading = false;
      });
    }
  }

  Future<void> _fetchChild() async {
    final uri = Uri.parse("$kBackendBaseUrl/children/${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is Map<String, dynamic>) {
        setState(() => _child = Child.fromJson(raw));
      }
    } else {
      throw Exception("Could not load child (${resp.statusCode})");
    }
  }

  Future<void> _fetchEvents() async {
    final uri =
        Uri.parse("$kBackendBaseUrl/events/child/${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        setState(() {
          _events = raw
              .whereType<Map<String, dynamic>>()
              .map(ChildEvent.fromJson)
              .toList();
        });
      }
    } else {
      debugPrint("ChildProfilePage: events load failed ${resp.statusCode}");
    }
  }


  Future<void> _fetchFeverProfile() async {
    final uri = Uri.parse("$kBackendBaseUrl/fever-profile/child/${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is Map<String, dynamic>) {
        setState(() => _feverProfile = FeverProfile.fromJson(raw));
      }
    } else {
      debugPrint("ChildProfilePage: fever profile load failed ${resp.statusCode}");
    }
  }

  Future<void> _fetchSensors() async {
    final uri =
        Uri.parse("$kCompanionBaseUrl/sensors/?child_id=${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        setState(() {
          _sensors = raw
              .whereType<Map<String, dynamic>>()
              .map(Sensor.fromJson)
              .toList();
        });
      }
    } else {
      debugPrint("ChildProfilePage: sensors load failed ${resp.statusCode}");
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  Color _accountColor(int index) {
    const fallbacks = [Color(0xFFB8D4FF), Color(0xFFFFD6E0), Color(0xFFD4F1C0)];
    return fallbacks[index % fallbacks.length];
  }

  Future<void> _fetchLastWeekFever() async {
    final uri = Uri.parse("$kBackendBaseUrl/last-week-fever/child/${widget.childId}/refresh");
    final resp = await http.post(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is Map<String, dynamic>) {
        setState(() => _lastWeekFever = LastWeekFever.fromJson(raw));
      }
    } else {
      debugPrint("ChildProfilePage: last week fever load failed ${resp.statusCode}");
    }
  }

  String _formatHour(int h) => '${h.toString().padLeft(2, '0')}:00';

  Widget _buildFeverProfileContent(AppColors c) {
    final fp = _feverProfile;

    if (fp == null) {
      return Text(
        "No fever profile data available yet.",
        style: TextStyle(color: c.textSecondary, fontSize: 13),
      );
    }

    final items = <Widget>[];

    // Peak fever window
    if (fp.peakFeverStartHour != null && fp.peakFeverEndHour != null) {
      final pct = fp.peakFeverFrequency != null
          ? ' (${(fp.peakFeverFrequency! * 100).toStringAsFixed(0)}% of fevers show this behavior)'
          : '';
      items.add(FeverProfileItem(
        icon: Icons.access_time,
        text: "Tends to spike between ${_formatHour(fp.peakFeverStartHour!)}–${_formatHour(fp.peakFeverEndHour!)}$pct",
      ));
    }

    // Medication effectiveness
    if (fp.medicationEffectiveness != null && fp.medicationEffectiveness!.isNotEmpty) {
      for (final entry in fp.medicationEffectiveness!.entries) {
        final med = entry.value;
        if (med.avgTimeToDropMinutes != null) {
          final mins = med.avgTimeToDropMinutes!.toStringAsFixed(0);
          items.add(FeverProfileItem(
            icon: Icons.medication,
            text: "Temperature drops ~$mins min after ${entry.key}",
          ));
        }
      }
    }

    // Total episodes + highest temp
    if (fp.totalFeverEpisodes > 0) {
      items.add(FeverProfileItem(
        icon: Icons.thermostat,
        text: "${fp.totalFeverEpisodes} fever episode${fp.totalFeverEpisodes == 1 ? '' : 's'} in the last ${fp.analysisPeriodDays} days"
            "${fp.highestRecordedTemp != null ? ' · peak ${TemperatureUnitNotifier.instance.format(fp.highestRecordedTemp!)}' : ''}",
      ));
    }

    // Avg duration
    if (fp.avgFeverDurationMinutes != null) {
      final hrs = (fp.avgFeverDurationMinutes! / 60).toStringAsFixed(1);
      items.add(FeverProfileItem(
        icon: Icons.timer,
        text: "Average fever duration: $hrs hours",
      ));
    }

    if (items.isEmpty) {
      return Text(
        "Not enough data to build a profile yet.",
        style: TextStyle(color: c.textSecondary, fontSize: 13),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          items[i],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (_loading) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: const SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _child == null) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error ?? "Child not found"),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loadAll,
                  child: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final child = _child!;
    String ageLabel = 'Age: –';
    if (child.dateOfBirth != null) {
      try {
        final dob = DateTime.parse(child.dateOfBirth!);
        final now = DateTime.now();
        int years = now.year - dob.year;
        final hasBirthday = (now.month > dob.month) ||
            (now.month == dob.month && now.day >= dob.day);
        if (!hasBirthday) years--;
        if (years < 0) years = 0;
        ageLabel = 'Age: $years years';
      } catch (_) {}
    }

    final hasLinkedSensor = _sensors.isNotEmpty;
    final firstSensor = hasLinkedSensor ? _sensors.first : null;

    final historyTags = child.medicalHistory == null
        ? <String>[]
        : child.medicalHistory!
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Child Profile",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    color: c.textPrimary,
                    onPressed: _loadAll,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Profile Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/images/child.png',
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          child.name,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Code: ${child.code ?? 'Unknown'}",
                          style: TextStyle(
                              color: c.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ageLabel,
                          style: TextStyle(
                              color: c.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        if (historyTags.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            children: historyTags
                                .map((t) => ChildTag(label: t))
                                .toList(),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  ChildSection(
                    title: "Fever Profile",
                    child: _buildFeverProfileContent(c),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.buttonBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => saveChildReportAsPdf(
                        _child!,
                        _events,
                        lastWeekFever: _lastWeekFever,
                        feverDays: _lastWeekFever?.feverDayCount ?? 0,
                        seizures: _lastWeekFever?.seizureCount ?? 0,
                        medicationDoses: _lastWeekFever?.medicationCount ?? 0,
                      ),
                      child: const Text(
                        "Save report as PDF",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  ChildSection(
                    title: "Last Week's Statistics",
                    child: _lastWeekFever == null
                        ? Text(
                            "Stats unavailable",
                            style: TextStyle(
                                color: c.textSecondary, fontSize: 13),
                          )
                        : Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              Text(
                                  "Fever Days: ${_lastWeekFever!.feverDayCount}",
                                  style: TextStyle(
                                      color: c.textPrimary, fontSize: 13)),
                              Text(
                                  "Seizures: ${_lastWeekFever!.seizureCount}",
                                  style: TextStyle(
                                      color: c.textPrimary, fontSize: 13)),
                              Text(
                                  "Medication Doses: ${_lastWeekFever!.medicationCount}",
                                  style: TextStyle(
                                      color: c.textPrimary, fontSize: 13)),
                            ],
                          ),
                  ),

                  const SizedBox(height: 16),

                  ChildSection(
                    title: "Linked Accounts",
                    child: child.parents.isEmpty
                        ? Text(
                            "No linked accounts",
                            style: TextStyle(
                                color: c.textSecondary, fontSize: 13),
                          )
                        : Row(
                            children: [
                              for (int i = 0; i < child.parents.length; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                PopupMenuButton<void>(
                                  tooltip: '',
                                  offset: const Offset(0, 56),
                                  itemBuilder: (_) => [
                                    PopupMenuItem<void>(
                                      enabled: false,
                                      child: Text(
                                        child.parents[i].name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  child: AccountCircle(
                                    initials: _initials(child.parents[i].name),
                                    color: _accountColor(i),
                                  ),
                                ),
                              ],
                            ],
                          ),
                  ),

                  const SizedBox(height: 16),

                  ChildSection(
                    title: "Linked Sensors",
                    child: firstSensor != null
                        ? SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFB8D4FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SensorDetailsPage(
                                      childId: widget.childId,
                                      sensorId: firstSensor.id,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                firstSensor.name,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFB8D4FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ScanSensorScreen(childId: widget.childId),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: Colors.black,
                                size: 24,
                              ),
                              label: const Text(
                                "Add Sensor",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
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
      ),
    );
  }

}
