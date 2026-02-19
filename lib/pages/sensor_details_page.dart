import 'dart:convert';

import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/widgets/big_button.dart';
import 'package:flutter/material.dart';
import 'package:feverdream_frontend/widgets/app_scaffold.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:http/http.dart' as http;

/// Helper to navigate back to HomeScreen
void _openRootHome(BuildContext context, {int index = 0}) {
  // Navigate to the selected tab first
  HomeScreen.navigateToTab(index);
  // Then pop back to the HomeScreen
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class SensorDetailsPage extends StatefulWidget {
  final int childId;
  final int sensorId;

  const SensorDetailsPage({
    super.key,
    required this.childId,
    required this.sensorId,
  });

  @override
  State<SensorDetailsPage> createState() => _SensorDetailsPageState();
}

class _SensorDetailsPageState extends State<SensorDetailsPage> {
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _sensor;
  List<Map<String, dynamic>> _readings = [];

  double? _lastValue;
  String? _lastStatus;
  double? _avg;
  double? _max;
  double? _min;

  bool _disconnecting = false;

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
        _fetchSensor(),
        _fetchReadings(),
      ]);
      _computeStats();
      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (e, st) {
      debugPrint("SensorDetailsPage: exception $e\n$st");
      if (mounted) {
        setState(() {
          _error = "Failed to load sensor details: $e";
          _loading = false;
        });
      }
    }
  }

  Future<void> _fetchSensor() async {
    final uri =
        Uri.parse("$kBackendBaseUrl/sensors/${widget.sensorId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is Map<String, dynamic>) {
        if (!mounted) return;
        setState(() {
          _sensor = raw;
        });
      }
    } else {
      throw Exception("Could not load sensor (${resp.statusCode})");
    }
  }

  Future<void> _fetchReadings() async {
    final uri = Uri.parse(
        "$kBackendBaseUrl/temperature/child/${widget.childId}?range_hours=24");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        if (!mounted) return;
        setState(() {
          _readings = raw.whereType<Map<String, dynamic>>().toList();
        });
      }
    } else {
      debugPrint(
          "SensorDetailsPage: readings load failed ${resp.statusCode}");
    }
  }

  void _computeStats() {
    if (_readings.isEmpty) {
      setState(() {
        _lastValue = null;
        _lastStatus = null;
        _avg = null;
        _max = null;
        _min = null;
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
    final lastStatus = last['status'] as String?;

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
      _lastValue = lastVal;
      _lastStatus = lastStatus;
      _avg = avg;
      _max = mx;
      _min = mn;
    });
  }

  Future<void> _disconnectSensor() async {
    if (_disconnecting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Disconnect sensor"),
        content: const Text(
          "Are you sure you want to disconnect this sensor from the child?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text("Disconnect"),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _disconnecting = true);

    try {
      final uri =
          Uri.parse("$kBackendBaseUrl/sensors/${widget.sensorId}");
      final resp = await http.delete(uri);

      if (!mounted) return;

      if (resp.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Sensor disconnected"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to disconnect sensor (${resp.statusCode})",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error disconnecting sensor: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _disconnecting = false);
      }
    }
  }

  // Wrapper with correct VoidCallback type for BigButton
  void _onDisconnectPressed() {
    if (_disconnecting) return;
    _disconnectSensor(); // fire-and-forget
  }

  void _readSensorData() {
    _loadAll();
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

    if (_error != null || _sensor == null) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error ?? "Sensor not found"),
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

    final sensorName =
        _sensor!['name'] as String? ?? 'Temperature Sensor';
    final placement =
        _sensor!['placement'] as String? ?? 'Unknown placement';
    final isActive = _sensor!['is_active'] as bool? ?? true;

    final lastValueStr =
        _lastValue != null ? "${_lastValue!.toStringAsFixed(1)}°C" : "--";
    final statusStr = _lastStatus ?? (isActive ? "Normal" : "Offline");
    final avgStr =
        _avg != null ? "${_avg!.toStringAsFixed(1)}°C" : "--";
    final maxStr =
        _max != null ? "${_max!.toStringAsFixed(1)}°C" : "--";
    final minStr =
        _min != null ? "${_min!.toStringAsFixed(1)}°C" : "--";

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
                    "Sensor Details",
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
                    onPressed: _readSensorData,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Temperature Sensor Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.inputFieldBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sensorName,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          placement,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(
                              isActive
                                  ? Icons.battery_4_bar
                                  : Icons.power_off,
                              color: isActive
                                  ? Colors.lightBlue[200]
                                  : Colors.redAccent,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isActive
                                  ? "Status: Connected"
                                  : "Status: Offline",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFB8D4FF),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Last Reading",
                                      style: TextStyle(
                                        color: Colors.grey[800],
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      lastValueStr,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: c.buttonPink,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Status",
                                      style: TextStyle(
                                        color: Colors.grey[800],
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      statusStr,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Sensor Data Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.inputFieldBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Sensor Data (last 24h)",
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDataRow("Average Temp:", avgStr, c),
                        const SizedBox(height: 12),
                        _buildDataRow("Max Temp:", maxStr, c),
                        const SizedBox(height: 12),
                        _buildDataRow("Min Temp:", minStr, c),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  BigButton(
                    text: _disconnecting
                        ? "Disconnecting..."
                        : "Disconnect Sensor",
                    onPressed:
                        _disconnecting ? null : _onDisconnectPressed,
                    backgroundColor: const Color(0xFFB8D4FF),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, AppColors c) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 16,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
