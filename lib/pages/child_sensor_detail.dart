import 'dart:convert';

import 'package:feverdream_frontend/pages/add_event_page.dart';
import 'package:feverdream_frontend/pages/add_manual_temperature_page.dart';
import 'package:feverdream_frontend/pages/child_profile_page.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:http/http.dart' as http;

/// Child sensor detail page: one child, one sensor timeline.
class ChildSensorDetailPage extends StatefulWidget {
  final int childId;
  final int sensorId;

  const ChildSensorDetailPage({
    super.key,
    required this.childId,
    required this.sensorId,
  });

  @override
  State<ChildSensorDetailPage> createState() => _ChildSensorDetailPageState();
}

class _ChildSensorDetailPageState extends State<ChildSensorDetailPage> {
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _child;
  List<Map<String, dynamic>> _readings = [];
  List<Map<String, dynamic>> _events = [];

  double? _currentTemp;
  double? _avg;
  double? _min;
  double? _max;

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
        _fetchReadings(),
        _fetchEvents(),
      ]);
      _computeStats();
      setState(() => _loading = false);
    } catch (e, st) {
      debugPrint("ChildSensorDetailPage: exception $e\n$st");
      setState(() {
        _error = "Failed to load data: $e";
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
        setState(() {
          _child = raw;
        });
      }
    } else {
      throw Exception("Could not load child (${resp.statusCode})");
    }
  }

  Future<void> _fetchReadings() async {
    final uri = Uri.parse(
        "$kBackendBaseUrl/temperature/child/${widget.childId}?range_hours=24");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        setState(() {
          _readings = raw.whereType<Map<String, dynamic>>().toList();
        });
      }
    } else {
      debugPrint(
          "ChildSensorDetailPage: readings load failed ${resp.statusCode}");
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
          _events = raw.whereType<Map<String, dynamic>>().toList();
        });
      }
    } else {
      debugPrint(
          "ChildSensorDetailPage: events load failed ${resp.statusCode}");
    }
  }

  void _computeStats() {
    if (_readings.isEmpty) {
      setState(() {
        _currentTemp = null;
        _avg = null;
        _min = null;
        _max = null;
      });
      return;
    }

    _readings.sort((a, b) {
      final t1 = a['recorded_at'] as String?;
      final t2 = b['recorded_at'] as String?;
      if (t1 == null || t2 == null) return 0;
      return t1.compareTo(t2);
    });

    final last = _readings.last;
    final lastVal = (last['value'] as num?)?.toDouble();

    double sum = 0;
    double? mx;
    double? mn;
    int count = 0;

    for (final r in _readings) {
      final v = (r['value'] as num?)?.toDouble();
      if (v == null) continue;
      sum += v;
      count++;
      mx = mx == null ? v : (v > mx ? v : mx);
      mn = mn == null ? v : (v < mn ? v : mn);
    }

    final avg = count > 0 ? sum / count : null;

    setState(() {
      _currentTemp = lastVal;
      _avg = avg;
      _max = mx;
      _min = mn;
    });
  }

  void _openAddEvent() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEventPage(childId: widget.childId),
      ),
    );
  }

  Future<void> _openAddManualTemperature() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AddManualTemperaturePage(childId: widget.childId),
      ),
    );
    if (added == true) {
      _loadAll();
    }
  }

  void _openChildProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChildProfilePage(childId: widget.childId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (_loading) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _child == null) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error ?? "Data not found"),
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

    final name = _child!['name'] as String? ?? 'Child';
    final lastTempStr = _currentTemp != null
        ? "${_currentTemp!.toStringAsFixed(1)}°C"
        : "--";
    final avgStr = _avg != null ? "${_avg!.toStringAsFixed(1)}°C" : "--";
    final maxStr = _max != null ? "${_max!.toStringAsFixed(1)}°C" : "--";
    final minStr = _min != null ? "${_min!.toStringAsFixed(1)}°C" : "--";

    final recentEvents = _events
      ..sort((a, b) {
        final t1 = a['occurred_at'] as String?;
        final t2 = b['occurred_at'] as String?;
        if (t1 == null || t2 == null) return 0;
        return t2.compareTo(t1); // newest first
      });

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddManualTemperature,
        tooltip: "Record temperature",
        backgroundColor: c.buttonPink,
        child: const Icon(Icons.thermostat, color: Colors.black),
      ),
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
                    name,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.person),
                    color: c.textPrimary,
                    onPressed: _openChildProfile,
                  ),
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
                  // Current temperature card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFB8D4FF),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.thermostat,
                            color: Colors.black,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Current temperature",
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lastTempStr,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Min / Max / Avg card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn("Min", minStr, c),
                        _buildStatColumn("Avg", avgStr, c),
                        _buildStatColumn("Max", maxStr, c),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Recent events list
                  Text(
                    "Recent events",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (recentEvents.isEmpty)
                    Text(
                      "No events recorded yet.",
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13,
                      ),
                    )
                  else
                    ...recentEvents
                        .take(5)
                        .map((e) => _buildEventRow(e, c))
                        .toList(),

                  const SizedBox(height: 24),

                  // Add event button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.buttonPink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _openAddEvent,
                      icon: const Icon(Icons.add, color: Colors.black),
                      label: const Text(
                        "Add event",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 15,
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
    );
  }

  Widget _buildStatColumn(String label, String value, AppColors c) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEventRow(Map<String, dynamic> e, AppColors c) {
    final type = e['type'] as String? ?? 'event';
    final desc = e['description'] as String? ?? '';
    final occurredAtStr = e['occurred_at'] as String?;
    DateTime? occurredAt;
    if (occurredAtStr != null) {
      try {
        occurredAt = DateTime.parse(occurredAtStr);
      } catch (_) {}
    }
    final timeLabel = occurredAt != null
        ? "${occurredAt.hour.toString().padLeft(2, '0')}:${occurredAt.minute.toString().padLeft(2, '0')}"
        : '';

    IconData icon;
    Color color;
    if (type == 'medication') {
      icon = Icons.medication_liquid_outlined;
      color = c.buttonPink;
    } else if (type == 'seizure') {
      icon = Icons.bolt_rounded;
      color = Colors.redAccent;
    } else {
      icon = Icons.sticky_note_2_outlined;
      color = c.buttonBlue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              desc.isEmpty ? type : desc,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
          if (timeLabel.isNotEmpty)
            Text(
              timeLabel,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }
}
