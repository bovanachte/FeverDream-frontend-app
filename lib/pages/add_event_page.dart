import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:flutter/material.dart";
/// ----------------------------------------------
/// ADD EVENT PAGE
/// ----------------------------------------------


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

class AddEventPage extends StatefulWidget {
  const AddEventPage({super.key});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

enum EventType { medication, seizure, note }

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

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom‑nav‑item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}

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