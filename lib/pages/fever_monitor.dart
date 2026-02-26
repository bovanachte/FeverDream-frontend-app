import 'dart:convert';

import "package:feverdream_frontend/pages/child_sensor_detail.dart";
import "package:feverdream_frontend/pages/login.dart";
import "package:feverdream_frontend/widgets/patient_card.dart";
import "package:feverdream_frontend/pages/settings_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  /// Each child item contains:
  /// { id, name, latest_temp, last_updated, primary_sensor_id }
  List<Map<String, dynamic>> _children = [];

  @override
  void initState() {
    super.initState();
    _loadParentAndChildren();
    // Show alert dialog after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showFeverAlert();
    });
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
      final profileData = jsonDecode(profileResp.body);
      final parentId = profileData['id'] as int?;
      if (parentId == null) {
        throw Exception("Parent profile missing id");
      }
      _parentId = parentId;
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

  Future<void> _fetchAllChildren() async {
    if (_parentId == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // 1) Get children for parent (correct endpoint)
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

      final List<Map<String, dynamic>> children =
          raw.whereType<Map<String, dynamic>>().toList();

      // 2) For each child, fetch latest temp + sensors
      final List<Map<String, dynamic>> enriched = [];
      for (final child in children) {
        final cid = child['id'] as int?;
        if (cid == null) continue;

        double? latestTemp;
        double? previousTemp;
        String lastUpdated = "";
        int? primarySensorId;

        try {
          // latest readings
          final tempUri = Uri.parse(
              "$kBackendBaseUrl/temperature/child/$cid");
          final tempResp = await http.get(tempUri);
          if (tempResp.statusCode == 200) {
            final tempsRaw = jsonDecode(tempResp.body);
            if (tempsRaw is List && tempsRaw.isNotEmpty) {
              final readings =
                  tempsRaw.whereType<Map<String, dynamic>>().toList();
              readings.sort((a, b) {
                final t1 = a['recorded_at'] as String?;
                final t2 = b['recorded_at'] as String?;
                if (t1 == null || t2 == null) return 0;
                return t1.compareTo(t2);
              });
              final last = readings.last;
              latestTemp =
                  (last['value'] as num?)?.toDouble();
              if (readings.length >= 2) {
                previousTemp =
                    (readings[readings.length - 2]['value'] as num?)
                        ?.toDouble();
              }
              final tStr = last['recorded_at'] as String?;
              if (tStr != null) {
                final dt = DateTime.tryParse(tStr);
                if (dt != null) {
                  final now = DateTime.now();
                  final diff = now.difference(dt);
                  if (diff.inMinutes < 60) {
                    lastUpdated = "${diff.inMinutes} min ago";
                  } else if (diff.inHours < 24) {
                    lastUpdated = "${diff.inHours} h ago";
                  } else {
                    lastUpdated = "${diff.inDays} d ago";
                  }
                }
              }
            }
          }

          // sensors belonging to this child
          final sensorsUri =
              Uri.parse("$kBackendBaseUrl/sensors/child/$cid");
          final sensorsResp = await http.get(sensorsUri);
          if (sensorsResp.statusCode == 200) {
            final sensRaw = jsonDecode(sensorsResp.body);
            if (sensRaw is List && sensRaw.isNotEmpty) {
              final sensors =
                  sensRaw.whereType<Map<String, dynamic>>().toList();
              // pick first as primary for now
              primarySensorId = sensors.first['id'] as int?;
            }
          }
        } catch (_) {
          // ignore per-child errors; child still appears without temp
        }

        enriched.add({
          ...child,
          "latest_temp": latestTemp,
          "previous_temp": previousTemp,
          "last_updated": lastUpdated,
          "primary_sensor_id": primarySensorId,
        });
      }

      setState(() {
        _children = enriched;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _showFeverAlert() {
    // For now always show the demo alert; later you can make this conditional.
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
                    Text(
                      "Fever Alert",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon:
                          Icon(Icons.close, color: c.textPrimary),
                      onPressed: () =>
                          Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Alert message
                Text(
                  "A child's fever is rising too fast",
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                // Noted button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.alertBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 14),
                    ),
                    onPressed: () =>
                        Navigator.of(context).pop(),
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
                  onPressed: _fetchAllChildren,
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

          const SizedBox(height: 8),
          Expanded(
            child: _children.isEmpty
                ? Center(
                    child: Padding(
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
                  )
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _children.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final child = _children[index];
                final name = child['name'] as String? ?? 'Child';
                final temp = child['latest_temp'] as double?;
                final prevTemp = child['previous_temp'] as double?;
                final lastUpdated =
                    (child['last_updated'] as String?) ?? '';
                final sensorId =
                    child['primary_sensor_id'] as int?;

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
                  onTap: sensorId == null
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChildSensorDetailPage(
                                childId: child['id'] as int,
                                sensorId: sensorId,
                              ),
                            ),
                          );
                        },
                  child: PatientCard(
                    name: name,
                    lastUpdated: lastUpdated.isEmpty
                        ? "No recent data"
                        : lastUpdated,
                    temperature: temp ?? 0,
                    trendIcon: trendIcon,
                    isSelected: false,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
