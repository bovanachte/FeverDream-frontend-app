import 'dart:convert';

import 'package:feverdream_frontend/models/child.dart';
import 'package:feverdream_frontend/models/child_event.dart';
import 'package:feverdream_frontend/models/temperature_reading.dart';
import 'package:feverdream_frontend/pages/add_event_page.dart';
import 'package:feverdream_frontend/pages/add_manual_temperature_page.dart';
import 'package:feverdream_frontend/pages/child_profile_page.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/widgets/app_scaffold.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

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

const _rangeOptions = [
  (label: '1 h', hours: 1),
  (label: '6 h', hours: 6),
  (label: '24 h', hours: 24),
  (label: '3 d', hours: 72),
  (label: '1 week', hours: 168),
];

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
    final cutoff = DateTime.now().subtract(
      Duration(hours: _selectedRangeHours),
    );
    return _allReadings.where((r) => r.recordedAt.isAfter(cutoff)).toList();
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
    final lastTempStr = _currentTemp != null
        ? "${_currentTemp!.toStringAsFixed(1)}°C"
        : "--";
    final avgStr = _avg != null ? "${_avg!.toStringAsFixed(1)}°C" : "--";
    final maxStr = _max != null ? "${_max!.toStringAsFixed(1)}°C" : "--";
    final minStr = _min != null ? "${_min!.toStringAsFixed(1)}°C" : "--";

    final recentEvents = [..._events]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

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
                        _buildStatColumn("Min", minStr, c),
                        _buildStatColumn("Avg", avgStr, c),
                        _buildStatColumn("Max", maxStr, c),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Temperature chart
                  _buildTemperatureChart(c),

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

                  
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemperatureChart(AppColors c) {
    final visible = _visibleReadings;
    final hasData = visible.isNotEmpty;

    // Compute chart values — fall back to a neutral range when there's no data
    // so the LineChart widget stays in the tree and can animate.
    final first = hasData ? visible.first.recordedAt : DateTime.now();
    final spots = hasData
        ? visible.map((r) {
            final hours =
                r.recordedAt.difference(first).inMinutes / 60.0;
            return FlSpot(hours, r.value);
          }).toList()
        : <FlSpot>[];
    final maxHours = hasData ? spots.last.x : 1.0;
    final temps = hasData ? visible.map((r) => r.value) : <double>[];
    final minY = hasData
        ? (temps.reduce((a, b) => a < b ? a : b) - 0.5).floorToDouble()
        : 35.0;
    final maxY = hasData
        ? (temps.reduce((a, b) => a > b ? a : b) + 0.5).ceilToDouble()
        : 42.0;
    final xInterval = maxHours > 12 ? 6.0 : maxHours > 4 ? 2.0 : 1.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Range selector
          Row(
            children: _rangeOptions.map((opt) {
              final selected = opt.hours == _selectedRangeHours;
              return GestureDetector(
                onTap: () => _changeRange(opt.hours),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? c.buttonBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    opt.label,
                    style: TextStyle(
                      color: selected ? Colors.black : c.textSecondary,
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Always keep LineChart in the tree so its animation plays.
          // Overlay a "no data" label when the visible window is empty.
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 180,
                child: LineChart(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  LineChartData(
                    minX: 0,
                    maxX: maxHours > 0 ? maxHours : 1,
                    minY: minY,
                    maxY: maxY,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.3,
                        color: c.buttonBlue,
                        barWidth: 2,
                        dotData: FlDotData(show: spots.length <= 30),
                        belowBarData: BarAreaData(
                          show: true,
                          color: c.buttonBlue.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        HorizontalLine(
                          y: 37.5,
                          color: Colors.orange,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            labelResolver: (_) => "37.5°",
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 9,
                            ),
                            alignment: Alignment.topRight,
                          ),
                        ),
                        HorizontalLine(
                          y: 38.5,
                          color: Colors.redAccent,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            labelResolver: (_) => "38.5°",
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 9,
                            ),
                            alignment: Alignment.topRight,
                          ),
                        ),
                      ],
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 1,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: c.textTertiary.withValues(alpha: 0.15),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            if (value == meta.max || value == meta.min) {
                              return const SizedBox.shrink();
                            }
                            return Text(
                              value.toStringAsFixed(0),
                              style: TextStyle(
                                color: c.textTertiary,
                                fontSize: 10,
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: hasData,
                          reservedSize: 22,
                          interval: xInterval,
                          getTitlesWidget: (value, meta) {
                            final dt = first.add(
                              Duration(minutes: (value * 60).round()),
                            );
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                DateFormat('HH:mm').format(dt),
                                style: TextStyle(
                                  color: c.textTertiary,
                                  fontSize: 9,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!hasData)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: c.cardBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "No data for this period",
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                ),
            ],
          ),
        ],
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
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            value,
            key: ValueKey(value),
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEventRow(ChildEvent e, AppColors c) {
    final type = e.type;
    final timeLabel =
        "${e.occurredAt.hour.toString().padLeft(2, '0')}:${e.occurredAt.minute.toString().padLeft(2, '0')}";

    IconData icon;
    Color color;
    String label;
    String? sublabel;

    if (type == 'medication') {
      icon = Icons.medication_liquid_outlined;
      color = c.buttonPink;
      final parts = [
        if (e.medicationName != null) e.medicationName!,
        if (e.medicationDose != null) '${e.medicationDose} mg',
      ];
      label = parts.isNotEmpty ? parts.join(' · ') : 'Medication';
      sublabel = e.description?.isNotEmpty == true ? e.description : null;
    } else if (type == 'seizure') {
      icon = Icons.bolt_rounded;
      color = Colors.redAccent;
      label = 'Seizure';
      sublabel = e.description?.isNotEmpty == true ? e.description : null;
    } else {
      icon = Icons.sticky_note_2_outlined;
      color = c.buttonBlue;
      label = e.description?.isNotEmpty == true ? e.description! : 'Note';
      sublabel = null;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 13,
                  ),
                ),
                if (sublabel != null)
                  Text(
                    sublabel,
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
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
