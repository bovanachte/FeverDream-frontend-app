import 'package:feverdream_frontend/api/event_api.dart';
import 'package:feverdream_frontend/utils/navigation_utils.dart';
import 'package:feverdream_frontend/models/child/child_event.dart';
import 'package:feverdream_frontend/models/chat/event_type.dart';
import 'package:feverdream_frontend/widgets/common/app_scaffold.dart';
import 'package:feverdream_frontend/widgets/fever/event_type_card.dart';
import 'package:feverdream_frontend/widgets/common/rounded_field.dart';
import 'package:feverdream_frontend/widgets/common/time_picker_field.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// ----------------------------------------------
/// ADD EVENT PAGE
/// ----------------------------------------------


class AddEventPage extends StatefulWidget {
  final int childId;

  const AddEventPage({
    super.key,
    required this.childId,
  });

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}


class _AddEventPageState extends State<AddEventPage> {
  EventType _selectedType = EventType.medication;
  String _selectedMedication = "Paracetamol";

  final TextEditingController _doseController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _otherMedicationController = TextEditingController();

  DateTime? _selectedTime;

  bool _saving = false;

  @override
  void dispose() {
    _doseController.dispose();
    _noteController.dispose();
    _otherMedicationController.dispose();
    super.dispose();
  }

  Future<void> _saveEvent() async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      final note = _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim();

      final ChildEvent event;
      switch (_selectedType) {
        case EventType.medication:
          event = ChildEvent(
            childId: widget.childId,
            type: "medication",
            occurredAt: _selectedTime ?? DateTime.now(),
            description: note,
            medicationName: _selectedMedication == "Other"
                ? (_otherMedicationController.text.trim().isEmpty
                    ? "Other"
                    : _otherMedicationController.text.trim())
                : _selectedMedication,
            medicationDose: _doseController.text.trim().isEmpty
                ? null
                : _doseController.text.trim(),
          );
          break;
        case EventType.seizure:
          event = ChildEvent(
            childId: widget.childId,
            type: "seizure",
            occurredAt: _selectedTime ?? DateTime.now(),
            description: note,
          );
          break;
        case EventType.note:
          event = ChildEvent(
            childId: widget.childId,
            type: "note",
            occurredAt: _selectedTime ?? DateTime.now(),
            description: note,
          );
          break;
      }

      await EventApi().createEvent(event);

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      final c = AppColors.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving event: $e"),
          backgroundColor: c.errorRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => openRootHome(context, index: i),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: c.textPrimary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Text(
                  "Add event",
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Type select
            Row(
              children: [
                EventTypeCard(
                  label: "Medication",
                  icon: Icons.medication_liquid_sharp,
                  selected: _selectedType == EventType.medication,
                  onTap: () =>
                      setState(() => _selectedType = EventType.medication),
                ),
                const SizedBox(width: 8),
                EventTypeCard(
                  label: "Seizure",
                  icon: Icons.bolt_rounded,
                  selected: _selectedType == EventType.seizure,
                  onTap: () =>
                      setState(() => _selectedType = EventType.seizure),
                ),
                const SizedBox(width: 8),
                EventTypeCard(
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

  Widget _buildMedicationDropdown(AppColors c) {
    const options = ["Paracetamol", "Ibuprofen", "Other"];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedMedication,
          isExpanded: true,
          dropdownColor: c.cardBackground,
          style: TextStyle(color: c.textPrimary, fontSize: 14),
          iconEnabledColor: c.textSecondary,
          items: options
              .map((m) => DropdownMenuItem(value: m, child: Text(m)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedMedication = v);
          },
        ),
      ),
    );
  }

  Widget _buildMedicationContent() {
    final c = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMedicationDropdown(c),
        if (_selectedMedication == "Other") ...[
          const SizedBox(height: 12),
          Text(
            "Medication name",
            style: TextStyle(color: c.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 6),
          RoundedField(controller: _otherMedicationController),
        ],
        const SizedBox(height: 24),
        Text(
          "Dose (mg)",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        RoundedField(controller: _doseController),
        const SizedBox(height: 16),
        Text(
          "Time",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        TimePickerField(
          value: _selectedTime,
          onChanged: (t) => setState(() => _selectedTime = t),
        ),
        const SizedBox(height: 16),
        Text(
          "Optional Note",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        RoundedField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
        ),
        const SizedBox(height: 8),
        Text(
          "This information helps your doctor see patterns.",
          style: TextStyle(color: c.textTertiary, fontSize: 11),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.buttonPink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saving ? null : _saveEvent,
            child: Text(
              _saving ? "Saving..." : "Save event",
              style: TextStyle(color: c.onAccent),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeizureContent() {
    final c = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Time",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        TimePickerField(
          value: _selectedTime,
          onChanged: (t) => setState(() => _selectedTime = t),
        ),
        const SizedBox(height: 16),
        Text(
          "Description",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        RoundedField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.buttonPink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saving ? null : _saveEvent,
            child: Text(
              _saving ? "Saving..." : "Save event",
              style: TextStyle(color: c.onAccent),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteOnlyContent() {
    final c = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Time",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        TimePickerField(
          value: _selectedTime,
          onChanged: (t) => setState(() => _selectedTime = t),
        ),
        const SizedBox(height: 16),
        Text(
          "Note",
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        RoundedField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.buttonPink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saving ? null : _saveEvent,
            child: Text(
              _saving ? "Saving..." : "Save event",
              style: TextStyle(color: c.onAccent),
            ),
          ),
        ),
      ],
    );
  }
}
