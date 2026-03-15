import 'dart:async';

import "package:feverdream_frontend/api/parent_api.dart";
import "package:feverdream_frontend/api/sensor_api.dart";
import "package:feverdream_frontend/api/temperature_api.dart";
import "package:feverdream_frontend/pages/sensor/child_sensor_detail.dart";
import "package:feverdream_frontend/pages/auth/login.dart";
import "package:feverdream_frontend/widgets/fever/fever_alert_dialog.dart";
import "package:feverdream_frontend/widgets/child/patient_card.dart";
import "package:feverdream_frontend/pages/settings/settings_page.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import 'package:feverdream_frontend/models/child/child_summary.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// ----------------------------------------------
/// HOME LIST (FEVER MONITOR) – TAB 0
/// ----------------------------------------------

class FeverMonitorPage extends StatefulWidget {
  const FeverMonitorPage({super.key});

  @override
  State<FeverMonitorPage> createState() => _FeverMonitorPageState();
}

class _FeverMonitorPageState extends State<FeverMonitorPage>
    with WidgetsBindingObserver {
  bool _loading = true;
  String? _error;
  int? _parentId;

  List<ChildSummary> _children = [];
  bool _refreshing = false;
  StreamSubscription<RemoteMessage>? _fcmSubscription;
  Timer? _autoRefreshTimer;

  final _parentApi = ParentApi();
  final _tempApi = TemperatureApi();
  final _sensorApi = SensorApi();

  @override
  void initState() {
    super.initState();
    _loadParentAndChildren();
    _fcmSubscription = FirebaseMessaging.onMessage.listen((message) {
      if (mounted) _showFeverAlert(message);
    });
    _autoRefreshTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _refresh(),
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fcmSubscription?.cancel();
    _autoRefreshTimer?.cancel();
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
      final profile = await ParentApi().getProfile(user.uid);
      if (profile == null) throw Exception("Parent profile not found");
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
      final children = await _parentApi.getChildren(_parentId!);

      // 2) For each child, fetch latest temp + sensors in parallel

      final List<ChildSummary> enriched = await Future.wait(
        children.map((child) async {
          double? latestTemp;
          double? previousTemp;
          String lastUpdated = "";
          int? primarySensorId;

          try {
            final readingsFuture = _tempApi.getReadings(child.id);
            final sensorsFuture = _sensorApi.getSensorsForChild(child.id);
            final readings = await readingsFuture;
            final sensors = await sensorsFuture;

            if (readings.isNotEmpty) {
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

            if (sensors.isNotEmpty) {
              primarySensorId = sensors.first.id;
            }
          } catch (_) {
            lastUpdated = "Error loading data";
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

      if (!mounted) return;
      setState(() {
        _children = enriched;
        if (!quiet) _loading = false;
      });
    } catch (e) {
      if (!quiet && mounted) {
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
      builder: (_) => FeverAlertDialog(
        title: title,
        body: body,
      ),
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
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChildSensorDetailPage(
                                childId: summary.child.id,
                                sensorId: summary.primarySensorId ?? 0,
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
                          temperature: temp,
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
