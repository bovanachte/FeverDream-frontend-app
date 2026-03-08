import 'dart:convert';

import 'package:feverdream_frontend/models/child.dart';
import 'package:feverdream_frontend/models/child_event.dart';
import 'package:feverdream_frontend/models/temperature_reading.dart';
import 'package:feverdream_frontend/pages/add_event_page.dart';
import 'package:feverdream_frontend/pages/add_manual_temperature_page.dart';
import 'package:feverdream_frontend/pages/child_profile_page.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:feverdream_frontend/widgets/app_scaffold.dart';
import 'package:feverdream_frontend/widgets/event_row.dart';
import 'package:feverdream_frontend/widgets/stat_column.dart';
import 'package:feverdream_frontend/widgets/temperature_chart.dart';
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
  bool _refreshing = false;
  String? _error;
  int _selectedRangeHours = 24;

  Child? _child;
  // TODO(performance): _allReadings fetches 1 week of data upfront and filters
  // client-side. This works for now but is wasteful — the backend should accept
  // a `range_hours` (or `start`/`end`) parameter and return only the requested
  // window. Move filtering to the server once the endpoint supports it.
  List<TemperatureReading> _allReadings = [];
  List<ChildEvent> _events = [];

  List<TemperatureReading> get _visibleReadings {
    if (_allReadings.isEmpty) return [];
    final cutoff = DateTime.now().subtract(Duration(hours: _selectedRangeHours));
    return _allReadings.where((r) => r.recordedAt.isAfter(cutoff)).toList();
  }

  List<ChildEvent> get _visibleEvents {
    if (_events.isEmpty) return [];
    final cutoff = DateTime.now().subtract(Duration(hours: _selectedRangeHours));
    return [..._events.where((e) => e.occurredAt.isAfter(cutoff))]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  }

  String get _rangeLabel {
    switch (_selectedRangeHours) {
      case 1:   return "last hour";
      case 6:   return "last 6h";
      case 24:  return "last 24h";
      case 72:  return "last 3 days";
      default:  return "last week";
    }
  }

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
          _child = Child.fromJson(raw);
        });
      }
    } else {
      throw Exception("Could not load child (${resp.statusCode})");
    }
  }

  Future<void> _fetchReadings() async {
    // Fetches the maximum window (1 week) so range buttons can filter client-side.
    // TODO(performance): replace with a server-side range_hours parameter once
    // the backend supports it, to avoid over-fetching.
    final uri = Uri.parse(
        "$kBackendBaseUrl/temperature/child/${widget.childId}?range_hours=168");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        setState(() {
          _allReadings = raw
              .whereType<Map<String, dynamic>>()
              .map(TemperatureReading.fromJson)
              .toList()
            ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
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
          _events = raw
              .whereType<Map<String, dynamic>>()
              .map(ChildEvent.fromJson)
              .toList();
        });
      }
    } else {
      debugPrint(
          "ChildSensorDetailPage: events load failed ${resp.statusCode}");
    }
  }

  void _computeStats() {
    final visible = _visibleReadings;

    if (_allReadings.isEmpty) {
      setState(() {
        _currentTemp = null;
        _avg = null;
        _min = null;
        _max = null;
      });
      return;
    }

    // Current temp is always the latest reading across all data.
    final lastVal = _allReadings.last.value;

    // Compute avg, min, max over the visible window.
    // Stats stay null if the window contains no readings.
    double? avg, mx, mn;
    if (visible.isNotEmpty) {
      double sum = 0;
      for (final r in visible) {
        final v = r.value;
        sum += v;
        mx = mx == null ? v : (v > mx ? v : mx);
        mn = mn == null ? v : (v < mn ? v : mn);
      }
      avg = sum / visible.length;
    }

    setState(() {
      _currentTemp = lastVal;
      _avg = avg;
      _max = mx;
      _min = mn;
    });
  }

  void _changeRange(int hours) {
    setState(() => _selectedRangeHours = hours);
    _computeStats();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await Future.wait([_fetchReadings(), _fetchEvents()]);
      _computeStats();
    } catch (e) {
      debugPrint("ChildSensorDetailPage: refresh error $e");
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _openAddEvent() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEventPage(childId: widget.childId),
      ),
    );
    _refresh();
  }

  Future<void> _openAddManualTemperature() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AddManualTemperaturePage(childId: widget.childId),
      ),
    );
    if (added == true) _refresh();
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

    void onNavTapped(int index) {
      Navigator.of(context).pop();
      HomeScreen.navigateToTab(index);
    }

    if (_loading) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: onNavTapped,
        body: const SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _child == null) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: onNavTapped,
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

    final name = _child!.name;
    final unit = TemperatureUnitNotifier.instance;
    final lastTempStr = _currentTemp != null ? unit.format(_currentTemp!) : "--";
    final avgStr = _avg != null ? unit.format(_avg!) : "--";
    final maxStr = _max != null ? unit.format(_max!) : "--";
    final minStr = _min != null ? unit.format(_min!) : "--";

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: onNavTapped,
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
                    icon: const Icon(Icons.refresh),
                    color: c.textPrimary,
                    onPressed: _refresh,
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
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                lastTempStr,
                                key: ValueKey(lastTempStr),
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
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
                        StatColumn(label: "Min", value: minStr),
                        StatColumn(label: "Avg", value: avgStr),
                        StatColumn(label: "Max", value: maxStr),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Temperature chart
                  TemperatureChart(
                    readings: _visibleReadings,
                    selectedRangeHours: _selectedRangeHours,
                    onRangeChanged: _changeRange,
                  ),

                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: c.buttonPink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _openChildProfile,
                          icon: const Icon(Icons.person, color: Colors.black, size: 18),
                          label: const Text(
                            "Child profile",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: c.buttonPink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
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
                  const SizedBox(height: 8),
                  // Recent events list
                  Text(
                    "Events · $_rangeLabel",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_visibleEvents.isEmpty)
                    Text(
                      "No events in this time window.",
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13,
                      ),
                    )
                  else
                    ..._visibleEvents.map((e) => EventRow(event: e)),

                  const SizedBox(height: 24),

                  
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}
