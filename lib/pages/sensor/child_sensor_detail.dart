import 'package:feverdream_frontend/api/child_api.dart';
import 'package:feverdream_frontend/api/event_api.dart';
import 'package:feverdream_frontend/api/temperature_api.dart';
import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/child/child_event.dart';
import 'package:feverdream_frontend/models/sensor/temperature_reading.dart';
import 'package:feverdream_frontend/pages/monitoring/add_event_page.dart';
import 'package:feverdream_frontend/pages/monitoring/add_manual_temperature_page.dart';
import 'package:feverdream_frontend/pages/child/child_profile_page.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:feverdream_frontend/widgets/common/app_scaffold.dart';
import 'package:feverdream_frontend/widgets/fever/event_row.dart';
import 'package:feverdream_frontend/widgets/common/stat_column.dart';
import 'package:feverdream_frontend/widgets/fever/temperature_chart.dart';
import 'package:flutter/material.dart';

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
      final results = await Future.wait([
        ChildApi().getChild(widget.childId),
        TemperatureApi().getReadings(widget.childId),
        EventApi().getEvents(widget.childId),
      ]);

      final allReadings = (results[1] as List<TemperatureReading>)
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
      final stats = _calculateStats(allReadings);

      setState(() {
        _child = results[0] as Child;
        _allReadings = allReadings;
        _events = results[2] as List<ChildEvent>;
        _currentTemp = stats.$1;
        _avg = stats.$2;
        _min = stats.$3;
        _max = stats.$4;
        _loading = false;
      });
    } catch (e, st) {
      debugPrint("ChildSensorDetailPage: exception $e\n$st");
      setState(() {
        _error = "Failed to load data: $e";
        _loading = false;
      });
    }
  }

  /// Pure computation — returns (currentTemp, avg, min, max) without calling setState.
  (double?, double?, double?, double?) _calculateStats(List<TemperatureReading> allReadings) {
    if (allReadings.isEmpty) return (null, null, null, null);

    final lastVal = allReadings.last.value;
    final cutoff = DateTime.now().subtract(Duration(hours: _selectedRangeHours));
    final visible = allReadings.where((r) => r.recordedAt.isAfter(cutoff)).toList();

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

    return (lastVal, avg, mn, mx);
  }

  void _computeStats() {
    final stats = _calculateStats(_allReadings);
    setState(() {
      _currentTemp = stats.$1;
      _avg = stats.$2;
      _min = stats.$3;
      _max = stats.$4;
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
      final results = await Future.wait([
        TemperatureApi().getReadings(widget.childId),
        EventApi().getEvents(widget.childId),
      ]);
      final allReadings = (results[0] as List<TemperatureReading>)
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
      final stats = _calculateStats(allReadings);
      setState(() {
        _allReadings = allReadings;
        _events = results[1] as List<ChildEvent>;
        _currentTemp = stats.$1;
        _avg = stats.$2;
        _min = stats.$3;
        _max = stats.$4;
      });
    } catch (e) {
      debugPrint("ChildSensorDetailPage: refresh error $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to refresh — check your connection"),
            backgroundColor: Colors.red,
          ),
        );
      }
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
        child: Icon(Icons.thermostat, color: c.onAccent),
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
              child: RefreshIndicator(
                onRefresh: _refresh,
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
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.avatarBackground,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.thermostat,
                            color: c.onAccent,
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

                  // Min / Max / Avg temperature card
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
                          icon: Icon(Icons.person, color: c.onAccent, size: 18),
                          label: Text(
                            "Child profile",
                            style: TextStyle(
                              color: c.onAccent,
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
                          icon: Icon(Icons.add, color: c.onAccent),
                          label: Text(
                            "Add event",
                            style: TextStyle(
                              color: c.onAccent,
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

                  const SizedBox(height: 80),


                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }

}
