import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";

/// ----------------------------------------------
/// SETTINGS PAGE  (via settings icoontje Home)
/// ----------------------------------------------

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom‑nav‑item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Dummy waarden & toggles – je kunt deze later koppelen aan echte state
  double attentionTemp = 37.5;
  double feverTemp = 38.0;
  double highFeverTemp = 38.5;
  double lowTemp = 35.0;

  bool rapidRiseAlert = true;
  bool rapidDropAlert = false;

  String repeatAlerts = "Never";
  String quietHours = "Set quiet hours (e.g. 22:00 - 07:00)";

  String dataStorage = "1 week";
  bool backupToCloud = true;

  bool darkMode = true;
  bool followSystemTheme = false;
  String fontSize = "Small";

  bool useAiDetection = true;
  bool useDataAnonymously = true;

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),
            const Text(
              "Settings",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),

            _SettingsSection(
              title: "Alerts & thresholds",
              child: Column(
                children: [
                  _LabeledField(
                    label:
                        "Attention: rising and above ${attentionTemp.toStringAsFixed(1)} °C",
                    trailingText:
                        "${attentionTemp.toStringAsFixed(1)} °C",
                    onTap: () {
                      // TODO: open slider dialog
                    },
                  ),
                  const SizedBox(height: 8),
                  _LabeledField(
                    label:
                        "Fever: above ${feverTemp.toStringAsFixed(1)} °C",
                    trailingText:
                        "${feverTemp.toStringAsFixed(1)} °C",
                    onTap: () {},
                  ),
                  const SizedBox(height: 8),
                  _LabeledField(
                    label:
                        "High fever: above ${highFeverTemp.toStringAsFixed(1)} °C",
                    trailingText:
                        "${highFeverTemp.toStringAsFixed(1)} °C",
                    onTap: () {},
                  ),
                  const SizedBox(height: 8),
                  _LabeledField(
                    label:
                        "Low temperature: below ${lowTemp.toStringAsFixed(1)} °C",
                    trailingText: "${lowTemp.toStringAsFixed(1)} °C",
                    onTap: () {},
                  ),
                  const SizedBox(height: 8),
                  _ToggleRow(
                    label: "Rapid rise alert",
                    value: rapidRiseAlert,
                    onChanged: (v) =>
                        setState(() => rapidRiseAlert = v),
                  ),
                  const SizedBox(height: 4),
                  _ToggleRow(
                    label: "Rapid drop alert",
                    value: rapidDropAlert,
                    onChanged: (v) =>
                        setState(() => rapidDropAlert = v),
                  ),
                  const SizedBox(height: 8),
                  _DropdownRow(
                    label: "Repeat alerts while abnormal",
                    value: repeatAlerts,
                    onTap: () {
                      // TODO: kies interval
                    },
                  ),
                  const SizedBox(height: 8),
                  _LabeledField(
                    label: "Quiet hours",
                    trailingText: quietHours,
                    onTap: () {
                      // TODO: stel quiet hours in
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _SettingsSection(
              title: "Sensors & data",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _TwoColumnTextRow(
                    left: "Sensor 1: Online",
                    right: "Battery: 80%",
                  ),
                  const SizedBox(height: 4),
                  const _TwoColumnTextRow(
                    left: "Sensor 2:",
                    right: "Battery: N/A",
                  ),
                  const SizedBox(height: 4),
                  const _TwoColumnTextRow(
                    left: "Sensor 3: Online",
                    right: "Battery: 65%",
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8EC3FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 10),
                      ),
                      onPressed: () {
                        // TODO: assign/unassign sensors
                      },
                      child: const Text(
                        "Assign/unassign to children",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DropdownRow(
                    label: "Data storage",
                    value: dataStorage,
                    onTap: () {
                      // TODO: kies retention
                    },
                  ),
                  const SizedBox(height: 8),
                  _ToggleRow(
                    label: "Backup to secure cloud",
                    value: backupToCloud,
                    onChanged: (v) =>
                        setState(() => backupToCloud = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _SettingsSection(
              title: "Appearance",
              child: Column(
                children: [
                  _ToggleRow(
                    label: "Dark mode",
                    value: darkMode,
                    onChanged: (v) =>
                        setState(() => darkMode = v),
                  ),
                  const SizedBox(height: 4),
                  _ToggleRow(
                    label: "Follow system theme",
                    value: followSystemTheme,
                    onChanged: (v) =>
                        setState(() => followSystemTheme = v),
                  ),
                  const SizedBox(height: 8),
                  _DropdownRow(
                    label: "Font size",
                    value: fontSize,
                    onTap: () {
                      // TODO: kies font size
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _SettingsSection(
              title: "AI & privacy",
              child: Column(
                children: [
                  _ToggleRow(
                    label: "Use AI for pattern detection",
                    value: useAiDetection,
                    onChanged: (v) =>
                        setState(() => useAiDetection = v),
                  ),
                  const SizedBox(height: 4),
                  _ToggleRow(
                    label: "Use my data anonymously",
                    value: useDataAnonymously,
                    onChanged: (v) =>
                        setState(() => useDataAnonymously = v),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Your data helps improve the app, but your personal info is never shared.",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Footer links
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    // TODO: open terms
                  },
                  child: const Text(
                    "Terms",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: open privacy
                  },
                  child: const Text(
                    "Privacy policy",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: delete account
                  },
                  child: const Text(
                    "Delete my account",
                    style: TextStyle(
                      color: Colors.pinkAccent,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

/// ---------- helper widgets voor settings ----------

class _SettingsSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String trailingText;
  final VoidCallback onTap;

  const _LabeledField({
    required this.label,
    required this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2B2C32),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                trailingText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DropdownRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down,
                color: Colors.white70, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ),
        Switch(
          value: value,
          activeColor: const Color(0xFFFFC1E5),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _TwoColumnTextRow extends StatelessWidget {
  final String left;
  final String right;

  const _TwoColumnTextRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ),
        Text(
          right,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
