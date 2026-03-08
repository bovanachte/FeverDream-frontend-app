import 'dart:async';
import 'dart:convert';

import "package:feverdream_frontend/pages/child_sensor_detail.dart";
import "package:feverdream_frontend/pages/login.dart";
import "package:feverdream_frontend/widgets/patient_card.dart";
import "package:feverdream_frontend/pages/settings_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:feverdream_frontend/models/child.dart';
import 'package:feverdream_frontend/models/child_summary.dart';
import 'package:feverdream_frontend/models/parent_profile.dart';
import 'package:feverdream_frontend/models/sensor.dart';
import 'package:feverdream_frontend/models/temperature_reading.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;

/// ----------------------------------------------
/// HOME LIST (FEVER MONITOR) – TAB 0
/// ----------------------------------------------

class FeverMonitorPage extends StatefulWidget {
  const FeverMonitorPage({super.key});

  @override
  State<FeverMonitorPage> createState() => _FeverMonitorPageState();
}

class _FeverMonitorPageState extends State<FeverMonitorPage> {
  bool _loading = true;
  String? _error;
  int? _parentId;

  List<ChildSummary> _children = [];
  bool _refreshing = false;
  StreamSubscription<RemoteMessage>? _fcmSubscription;

  @override
  void initState() {
    super.initState();
    _loadParentAndChildren();
    _fcmSubscription = FirebaseMessaging.onMessage.listen((message) {
      if (mounted) _showFeverAlert(message);
    });
  }

  @override
  void dispose() {
    _fcmSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadParentAndChildren() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
      return;
    }

    try {
      // Resolve numeric parentId from Firebase UID
      final profileUri =
          Uri.parse("$kBackendBaseUrl/parents/profile/${user.uid}");
      debugPrint(user.uid);
      final profileResp = await http.get(profileUri);
      if (profileResp.statusCode != 200) {
        throw Exception(
          "Failed to load parent profile: ${profileResp.statusCode}",
        );
      }
      final profile = ParentProfile.fromJson(
          jsonDecode(profileResp.body) as Map<String, dynamic>);
      _parentId = profile.id;
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
      return;
    }

    await _fetchAllChildren();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await _fetchAllChildren(quiet: true);
    } catch (e) {
      debugPrint("FeverMonitorPage: refresh error $e");
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _fetchAllChildren({bool quiet = false}) async {
    if (_parentId == null) return;

    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      // 1) Get children for parent
      final uri =
          Uri.parse("$kBackendBaseUrl/children/parents/$_parentId/children");
      final resp = await http.get(uri);

      if (resp.statusCode != 200) {
        throw Exception(
          "Failed to load children: ${resp.statusCode} ${resp.reasonPhrase}",
        );
      }

      final raw = jsonDecode(resp.body);
      if (raw is! List) {
        throw Exception("Unexpected children response format");
      }

      final List<Child> children = raw
          .whereType<Map<String, dynamic>>()
          .map(Child.fromJson)
          .toList();

      // 2) For each child, fetch latest temp + sensors in parallel
      final List<ChildSummary> enriched = await Future.wait(
        children.map((child) async {
          double? latestTemp;
          double? previousTemp;
          String lastUpdated = "";
          int? primarySensorId;

          try {
            // fire both requests concurrently
            final results = await Future.wait([
              http.get(Uri.parse("$kBackendBaseUrl/temperature/child/${child.id}")),
              http.get(Uri.parse("$kBackendBaseUrl/sensors/child/${child.id}")),
            ]);

            // parse temperature response
            final tempResp = results[0];
            if (tempResp.statusCode == 200) {
              final tempsRaw = jsonDecode(tempResp.body);
              if (tempsRaw is List && tempsRaw.isNotEmpty) {
                final readings = tempsRaw
                    .whereType<Map<String, dynamic>>()
                    .map(TemperatureReading.fromJson)
                    .toList();
                readings.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
                final last = readings.last;
                latestTemp = last.value;
                if (readings.length >= 2) {
                  previousTemp = readings[readings.length - 2].value;
                }
                final diff = DateTime.now().difference(last.recordedAt);
                if (diff.inMinutes < 1) {
                  lastUpdated = "Now";
                } else if (diff.inMinutes < 60) {
                  lastUpdated = "${diff.inMinutes} min ago";
                } else if (diff.inHours < 24) {
                  lastUpdated = "${diff.inHours} h ago";
                } else {
                  lastUpdated = "${diff.inDays} d ago";
                }
              }
            }

            // parse sensors response
            final sensorsResp = results[1];
            if (sensorsResp.statusCode == 200) {
              final sensRaw = jsonDecode(sensorsResp.body);
              if (sensRaw is List && sensRaw.isNotEmpty) {
                final sensors = sensRaw
                    .whereType<Map<String, dynamic>>()
                    .map(Sensor.fromJson)
                    .toList();
                primarySensorId = sensors.first.id;
              }
            }
          } catch (_) {
            // ignore per-child errors; child still appears without temp
          }

          return ChildSummary(
            child: child,
            latestTemp: latestTemp,
            previousTemp: previousTemp,
            lastUpdated: lastUpdated,
            primarySensorId: primarySensorId,
          );
        }),
      );

      setState(() {
        _children = enriched;
        if (!quiet) _loading = false;
      });
    } catch (e) {
      if (!quiet) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _showFeverAlert(RemoteMessage message) {
    final title = message.notification?.title ?? message.data['child_name'] ?? 'Alert';
    final body = message.notification?.body ?? 'Check on your child';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final c = AppColors.of(context);
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: c.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with title and close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: c.textPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  body,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.alertBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      "Noted",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (_loading) {
      return SafeArea(
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(c.buttonPink),
          ),
        ),
      );
    }

    if (_error != null) {
      return SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Error loading children",
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadParentAndChildren,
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
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: c.headerBackground,
            child: Row(
              children: [
                Icon(Icons.thermostat, color: c.textPrimary),
                const SizedBox(width: 8),
                Text(
                  "Fever Monitor",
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
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(Icons.settings, color: c.textPrimary),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const SettingsPage(previousTabIndex: 0),
                      ),
                    );
                  },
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
              color: c.buttonPink,
              backgroundColor: c.cardBackground,
              child: _children.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.sensors_off,
                                size: 64, color: c.textSecondary),
                            const SizedBox(height: 16),
                            Text(
                              "No sensors added",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Add a child to your profile and connect a sensor to start monitoring.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: _children.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final summary = _children[index];
                      final temp = summary.latestTemp;
                      final prevTemp = summary.previousTemp;

                      final IconData trendIcon;
                      if (temp != null && prevTemp != null) {
                        if (temp > prevTemp) {
                          trendIcon = Icons.arrow_upward;
                        } else if (temp < prevTemp) {
                          trendIcon = Icons.arrow_downward;
                        } else {
                          trendIcon = Icons.arrow_forward;
                        }
                      } else {
                        trendIcon = Icons.arrow_forward;
                      }

                      return GestureDetector(
                        onTap: summary.primarySensorId == null
                            ? null
                            : () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChildSensorDetailPage(
                                      childId: summary.child.id,
                                      sensorId: summary.primarySensorId!,
                                    ),
                                  ),
                                );
                                if (mounted) _refresh();
                              },
                        child: PatientCard(
                          name: summary.child.name,
                          lastUpdated: summary.lastUpdated.isEmpty
                              ? "No recent data"
                              : summary.lastUpdated,
                          temperature: temp ?? 0,
                          trendIcon: trendIcon,
                          isSelected: false,
                        ),
                      );
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
