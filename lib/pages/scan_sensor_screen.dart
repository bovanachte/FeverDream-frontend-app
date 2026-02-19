import "dart:convert";

import "package:feverdream_frontend/pages/sensor_placement_screen.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/config/api_config.dart";
import "package:http/http.dart" as http;

/// Helper to navigate back to root home
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => HomeScreen()),
    (route) => false,
  );
}

class ScanSensorScreen extends StatefulWidget {
  const ScanSensorScreen({super.key});

  @override
  State<ScanSensorScreen> createState() => _ScanSensorScreenState();
}

class _ScanSensorScreenState extends State<ScanSensorScreen> {
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;
  List<Map<String, dynamic>> _sensors = [];
  Map<String, dynamic>? _selectedSensor;

  Future<void> _scanForSensors() async {
    setState(() {
      _isScanning = true;
      _error = null;
      _sensors = [];
      _selectedSensor = null;
    });

    try {
      final uri = Uri.parse("$kBackendBaseUrl/sensors/discover");
      final resp = await http.get(uri);

      if (resp.statusCode == 200) {
        final raw = jsonDecode(resp.body);
        if (raw is List) {
          setState(() {
            _sensors = raw.whereType<Map<String, dynamic>>().toList();
          });
        } else {
          setState(() {
            _error = "Unexpected response format from server.";
          });
        }
      } else {
        setState(() {
          _error =
              "Error ${resp.statusCode}: ${resp.reasonPhrase ?? 'Unknown error'}";
        });
      }
    } catch (e) {
      setState(() {
        _error = "Could not scan for sensors: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _connectToSensor() async {
    if (_selectedSensor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a sensor first.")),
      );
      return;
    }

    final sensorId = _selectedSensor!["id"];
    if (sensorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selected sensor has no id.")),
      );
      return;
    }

    setState(() {
      _isConnecting = true;
      _error = null;
    });

    try {
      final uri = Uri.parse("$kBackendBaseUrl/sensors/connect");
      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"sensor_id": sensorId}),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        // Go to placement step with connected sensor
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SensorPlacementScreen(
              
            ),
          ),
        );
      } else {
        setState(() {
          _error =
              "Failed to connect: ${resp.statusCode} ${resp.reasonPhrase ?? ''}";
        });
      }
    } catch (e) {
      setState(() {
        _error = "Could not connect to sensor: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return AppScaffoldWithNav(
      selectedIndex: 1, // "Add" tab
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    "Add Sensor",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (_isScanning || _isConnecting)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),

            if (_error != null)
              Container(
                width: double.infinity,
                color: Colors.red.withOpacity(0.1),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Step 1 Container
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: c.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with checkmark
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "1. Scan Sensor",
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _sensors.isNotEmpty
                                        ? c.buttonPink
                                        : c.cardBackground,
                                  ),
                                  child: _sensors.isNotEmpty
                                      ? const Icon(
                                          Icons.check,
                                          size: 16,
                                          color: Colors.black,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Scan Sensor Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: c.buttonPink,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                ),
                                onPressed:
                                    _isScanning ? null : _scanForSensors,
                                child: Text(
                                  _isScanning
                                      ? "Scanning..."
                                      : "Scan for Sensors",
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // List of discovered sensors
                            if (_sensors.isEmpty && !_isScanning)
                              Text(
                                "No sensors found yet. Tap \"Scan for Sensors\" to search.",
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 13,
                                ),
                              )
                            else
                              Expanded(
                                child: ListView.builder(
                                  itemCount: _sensors.length,
                                  itemBuilder: (context, index) {
                                    final s = _sensors[index];
                                    final id = s["id"];
                                    final name =
                                        s["name"] as String? ?? "Sensor $id";
                                    final mac =
                                        s["mac_address"] as String? ?? "";
                                    final isSelected =
                                        identical(s, _selectedSensor);

                                    return ListTile(
                                      title: Text(
                                        name,
                                        style: TextStyle(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      subtitle: mac.isNotEmpty
                                          ? Text(
                                              mac,
                                              style: TextStyle(
                                                color: c.textSecondary,
                                                fontSize: 12,
                                              ),
                                            )
                                          : null,
                                      trailing: isSelected
                                          ? Icon(Icons.radio_button_checked,
                                              color: c.buttonPink)
                                          : Icon(Icons.radio_button_off,
                                              color: c.textSecondary),
                                      onTap: () {
                                        setState(() {
                                          _selectedSensor = s;
                                        });
                                      },
                                    );
                                  },
                                ),
                              ),

                            const SizedBox(height: 16),

                            // Connect button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: c.buttonPink,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                ),
                                onPressed: _isConnecting
                                    ? null
                                    : _connectToSensor,
                                child: Text(
                                  _isConnecting
                                      ? "Connecting..."
                                      : "Connect and Continue",
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
