import "package:flutter/material.dart";
import "package:feverdream_frontend/theme/app_colors.dart";

class SensorAssignmentPage extends StatefulWidget {
  const SensorAssignmentPage({super.key});

  @override
  State<SensorAssignmentPage> createState() => _SensorAssignmentPageState();
}

class _SensorAssignmentPageState extends State<SensorAssignmentPage> {
  // Mock data - replace with real data later
  final List<String> children = ["Emma", "Sophia", "Oliver"];

  // Sensor assignments: sensor ID -> child name (null if unassigned)
  Map<String, String?> sensorAssignments = {
    "Sensor 1": "Emma",
    "Sensor 2": null,
    "Sensor 3": "Oliver",
  };

  // Sensor info
  Map<String, Map<String, dynamic>> sensorInfo = {
    "Sensor 1": {"status": "Online", "battery": 80},
    "Sensor 2": {"status": "Offline", "battery": 0},
    "Sensor 3": {"status": "Online", "battery": 65},
  };

  void _showAssignmentDialog(String sensorId) {
    showDialog(
      context: context,
      builder: (context) {
        final c = AppColors.of(context);
        return AlertDialog(
          backgroundColor: c.cardBackground,
          title: Text(
            "Assign $sensorId",
            style: TextStyle(color: c.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Unassign option
              ListTile(
                title: Text(
                  "Unassigned",
                  style: TextStyle(
                    color: c.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                trailing: sensorAssignments[sensorId] == null
                    ? Icon(Icons.check, color: c.buttonBlue)
                    : null,
                onTap: () {
                  setState(() {
                    sensorAssignments[sensorId] = null;
                  });
                  Navigator.pop(context);
                },
              ),
              const Divider(color: Colors.white24),
              // Children options
              ...children.map((child) {
                final isAssigned = sensorAssignments[sensorId] == child;
                return ListTile(
                  title: Text(
                    child,
                    style: TextStyle(
                      color: isAssigned ? c.buttonBlue : c.textPrimary,
                      fontWeight: isAssigned ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isAssigned
                      ? Icon(Icons.check, color: c.buttonBlue)
                      : null,
                  onTap: () {
                    setState(() {
                      sensorAssignments[sensorId] = child;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Sensor Assignment",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Instructions
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Tap on a sensor to assign or unassign it to a child.",
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Sensor list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: sensorAssignments.keys.map((sensorId) {
                  final assignment = sensorAssignments[sensorId];
                  final info = sensorInfo[sensorId]!;
                  final isOnline = info["status"] == "Online";
                  final battery = info["battery"] as int;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Icon(
                        Icons.sensors,
                        color: isOnline ? c.buttonBlue : Colors.white30,
                        size: 32,
                      ),
                      title: Text(
                        sensorId,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            "${info["status"]} • Battery: $battery%",
                            style: TextStyle(
                              color: isOnline ? c.textSecondary : Colors.white30,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            assignment != null
                                ? "Assigned to: $assignment"
                                : "Unassigned",
                            style: TextStyle(
                              color: assignment != null
                                  ? const Color(0xFFFF8EC3)
                                  : Colors.white38,
                              fontSize: 12,
                              fontStyle: assignment == null
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.edit, color: c.buttonBlue),
                        onPressed: () => _showAssignmentDialog(sensorId),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
