import "package:flutter/material.dart";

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
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          "Assign $sensorId",
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Unassign option
            ListTile(
              title: const Text(
                "Unassigned",
                style: TextStyle(
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
              ),
              trailing: sensorAssignments[sensorId] == null
                  ? const Icon(Icons.check, color: Color(0xFF8EC3FF))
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
                    color: isAssigned ? const Color(0xFF8EC3FF) : Colors.white,
                    fontWeight: isAssigned ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: isAssigned
                    ? const Icon(Icons.check, color: Color(0xFF8EC3FF))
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFF1E1E1E),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Sensor Assignment",
                    style: TextStyle(
                      color: Colors.white,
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
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Tap on a sensor to assign or unassign it to a child.",
                style: TextStyle(
                  color: Colors.white70,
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
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Icon(
                        Icons.sensors,
                        color: isOnline ? const Color(0xFF8EC3FF) : Colors.white30,
                        size: 32,
                      ),
                      title: Text(
                        sensorId,
                        style: const TextStyle(
                          color: Colors.white,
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
                              color: isOnline ? Colors.white70 : Colors.white30,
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
                        icon: const Icon(Icons.edit, color: Color(0xFF8EC3FF)),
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
