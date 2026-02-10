import "package:feverdream_frontend/pages/add_sensor_screen.dart";
import "package:flutter/material.dart";

/// ----------------------------------------------
/// MAIN HOME SHELL WITH NAVBAR
/// ----------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onNavTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onNavTapped,
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          FeverMonitorPage(),
          AddPlaceholderPage(title: "Add"),
          AddPlaceholderPage(title: "Chatbot"),
          AddPlaceholderPage(title: "Profile"),
        ],
      ),
      // Alleen op Home-tab een floating action button om sensor toe te voegen
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFFF4FD8),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddSensorScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

/// ----------------------------------------------
/// HERBRUIKBARE SCAFFOLD MET NAVBAR
/// ----------------------------------------------
class AppScaffoldWithNav extends StatelessWidget {
  final int selectedIndex;
  final Widget body;
  final void Function(int) onDestinationSelected;
  final FloatingActionButton? floatingActionButton;

  const AppScaffoldWithNav({
    super.key,
    required this.selectedIndex,
    required this.body,
    required this.onDestinationSelected,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1E1E1E),
        selectedIndex: selectedIndex,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFFFF4FD8)),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon:
                Icon(Icons.add_circle, color: Color(0xFFFF4FD8)),
            label: "Add",
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon:
                Icon(Icons.chat_bubble, color: Color(0xFFFF4FD8)),
            label: "Chatbot",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFFFF4FD8)),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom‑nav‑item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}

/// ----------------------------------------------
/// HOME LIST (FEVER MONITOR) – TAB 0
/// ----------------------------------------------
class FeverMonitorPage extends StatelessWidget {
  const FeverMonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF1E1E1E),
            child: Row(
              children: const [
                Icon(Icons.thermostat, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  "Fever Monitor",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Icon(Icons.help_outline, color: Colors.white),
                SizedBox(width: 16),
                Icon(Icons.settings, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChildSensorDetailPage(),
                      ),
                    );
                  },
                  child: const PatientCard(
                    name: "Emma",
                    lastUpdated: "12 min ago",
                    temperature: 37.6,
                    trendIcon: Icons.arrow_upward,
                    isSelected: true,
                  ),
                ),
                const SizedBox(height: 12),
                const PatientCard(
                  name: "Sophia",
                  lastUpdated: "8 min ago",
                  temperature: 36.5,
                  trendIcon: Icons.arrow_forward,
                ),
                const SizedBox(height: 12),
                const PatientCard(
                  name: "Oliver",
                  lastUpdated: "5 min ago",
                  temperature: 38.7,
                  trendIcon: Icons.arrow_downward,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PatientCard extends StatelessWidget {
  final String name;
  final String lastUpdated;
  final double temperature;
  final IconData trendIcon;
  final bool isSelected;

  const PatientCard({
    super.key,
    required this.name,
    required this.lastUpdated,
    required this.temperature,
    required this.trendIcon,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor =
        isSelected ? const Color(0xFF1F2633) : const Color(0xFF1A1A1A);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: const Color(0xFF4D6BFF), width: 1.5)
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lastUpdated,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFF4FD8), Color(0xFFB067FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  trendIcon,
                  color: Colors.white,
                  size: 20,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      "${temperature.toStringAsFixed(1)}°C",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ----------------------------------------------
/// CHILD DETAIL PAGE (WORDT GEOPEND VAN EMMA)
/// ----------------------------------------------
class ChildSensorDetailPage extends StatelessWidget {
  const ChildSensorDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "Child Sensor Detail",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  // Header card
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Emma Johnson",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Age 4 · Romper: Torso",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: const [
                            Text(
                              "Connected",
                              style: TextStyle(
                                color: Color(0xFF7CFC7C),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Temperature big card
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 24, horizontal: 16),
                    child: Column(
                      children: const [
                        Text(
                          "37.6°C",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Rising slowly",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Graph placeholder
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          height: 120,
                          alignment: Alignment.center,
                          child: const Text(
                            "Graph placeholder",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: const [
                            RangeChip(label: "1 h"),
                            RangeChip(label: "6 h"),
                            RangeChip(label: "24 h", selected: true),
                            RangeChip(label: "3 d"),
                            RangeChip(label: "1 week"),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.medication_outlined,
                    title: "Nurofen 7.5 ml – 17:00",
                    color: const Color(0xFFFFC94D),
                  ),
                  const SizedBox(height: 8),
                  const InfoCard(
                    icon: Icons.warning_amber_rounded,
                    title:
                        "Twitching arms and legs – 1 min, child sleepy afterwards",
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFFF4FD8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                          onPressed: () {
                            // TODO: open child profile
                          },
                          child: const Text(
                            "Child Profile",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFC1E5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AddEventPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Add event",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RangeChip extends StatelessWidget {
  final String label;
  final bool selected;

  const RangeChip({super.key, required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: selected ? Colors.orange : Colors.white70,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        fontSize: 12,
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bg = const Color(0xFF1E1E1E);
    final iconColor = color ?? Colors.white70;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ----------------------------------------------
/// ADD EVENT PAGE
/// ----------------------------------------------
class AddEventPage extends StatefulWidget {
  const AddEventPage({super.key});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

enum EventType { medication, seizure, note }

class _AddEventPageState extends State<AddEventPage> {
  EventType _selectedType = EventType.medication;
  String _selectedMedication = "Paracetamol";

  final TextEditingController _doseController =
      TextEditingController(text: "138");
  final TextEditingController _timeController =
      TextEditingController(text: "Now");
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _doseController.dispose();
    _timeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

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
              "Add event",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),

            // Type select
            Row(
              children: [
                _EventTypeCard(
                  label: "Medication",
                  icon: Icons.medication_liquid_sharp,
                  selected: _selectedType == EventType.medication,
                  onTap: () =>
                      setState(() => _selectedType = EventType.medication),
                ),
                const SizedBox(width: 8),
                _EventTypeCard(
                  label: "Seizure",
                  icon: Icons.bolt_rounded,
                  selected: _selectedType == EventType.seizure,
                  onTap: () =>
                      setState(() => _selectedType = EventType.seizure),
                ),
                const SizedBox(width: 8),
                _EventTypeCard(
                  label: "Note",
                  icon: Icons.sticky_note_2_outlined,
                  selected: _selectedType == EventType.note,
                  onTap: () =>
                      setState(() => _selectedType = EventType.note),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_selectedType == EventType.medication)
              _buildMedicationContent()
            else if (_selectedType == EventType.seizure)
              _buildSeizureContent()
            else
              _buildNoteOnlyContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Medication bubbles
        Row(
          children: [
            _MedicationBubble(
              label: "Paracetamol",
              selected: _selectedMedication == "Paracetamol",
              onTap: () =>
                  setState(() => _selectedMedication = "Paracetamol"),
            ),
            const SizedBox(width: 8),
            _MedicationBubble(
              label: "Ibuprofen",
              selected: _selectedMedication == "Ibuprofen",
              onTap: () =>
                  setState(() => _selectedMedication = "Ibuprofen"),
            ),
            const SizedBox(width: 8),
            _MedicationBubble(
              label: "Other",
              selected: _selectedMedication == "Other",
              onTap: () => setState(() => _selectedMedication = "Other"),
            ),
          ],
        ),
        const SizedBox(height: 24),

        const Text(
          "Dose (mg)",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(controller: _doseController),

        const SizedBox(height: 16),
        const Text(
          "Time",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(controller: _timeController),

        const SizedBox(height: 16),
        const Text(
          "Optional Note",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
        ),
        const SizedBox(height: 8),
        const Text(
          "This information helps your doctor see patterns.",
          style: TextStyle(color: Colors.white54, fontSize: 11),
        ),

        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC1E5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              // TODO: Save event logic
              Navigator.of(context).pop();
            },
            child: const Text(
              "Save event",
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeizureContent() {
    // Voor nu simpel: enkel note + tijd, je kunt later uitbreiden
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Time",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(controller: _timeController),
        const SizedBox(height: 16),
        const Text(
          "Description",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC1E5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              // TODO: Save seizure event
              Navigator.of(context).pop();
            },
            child: const Text(
              "Save event",
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteOnlyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Time",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(controller: _timeController),
        const SizedBox(height: 16),
        const Text(
          "Note",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 6),
        _RoundedField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC1E5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              // TODO: Save note event
              Navigator.of(context).pop();
            },
            child: const Text(
              "Save event",
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}

class _EventTypeCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _EventTypeCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF30313A) : const Color(0xFF1E1E1E);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? Border.all(color: const Color(0xFFFF4FD8), width: 1.3)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicationBubble extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MedicationBubble({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF8EC3FF) : const Color(0xFF476B8E);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _RoundedField extends StatelessWidget {
  final TextEditingController controller;
  final int minLines;
  final int maxLines;

  const _RoundedField({
    super.key,
    required this.controller,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFFFF4FD8), width: 1),
        ),
      ),
    );
  }
}

/// ----------------------------------------------
/// PLACEHOLDER PAGES VOOR OVERIGE TABS
/// ----------------------------------------------
class AddPlaceholderPage extends StatelessWidget {
  final String title;

  const AddPlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "$title page",
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
